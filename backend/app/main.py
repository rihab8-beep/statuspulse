import os
from contextlib import asynccontextmanager
from typing import Any, Literal, cast

import psycopg
from fastapi import FastAPI, HTTPException
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from psycopg.rows import dict_row
from psycopg_pool import AsyncConnectionPool, PoolTimeout
from pydantic import BaseModel, Field
from starlette.exceptions import HTTPException as StarletteHTTPException

DATABASE_URL = os.environ["DATABASE_URL"]
CORS_ORIGINS = [o.strip() for o in os.getenv("CORS_ORIGIN", "http://localhost:3000").split(",")]

# Valeurs autorisées (API.md et init.sql)
ServiceStatus = Literal["UP", "DEGRADED", "DOWN"]
Severity = Literal["minor", "major", "critical"]
INCIDENT_ACTIVE = "active"
INCIDENT_RESOLVED = "resolved"

# Règle métier (API.md) : gravité d'un incident actif -> statut du service
SEVERITY_TO_STATUS = {
    "minor": "DEGRADED",
    "major": "DOWN",
    "critical": "DOWN",
}
STATUS_RANK = {"UP": 0, "DEGRADED": 1, "DOWN": 2}


def compute_status(severities: list[str]) -> str:
    """Statut du service = le pire statut parmi ses incidents actifs, sinon UP."""
    worst = "UP"
    for sev in severities:
        status = SEVERITY_TO_STATUS.get(sev, "DEGRADED")
        if STATUS_RANK[status] > STATUS_RANK[worst]:
            worst = status
    return worst


pool = AsyncConnectionPool(
    DATABASE_URL, open=False, kwargs={"row_factory": dict_row}
)


@asynccontextmanager
async def lifespan(_: FastAPI):
    await pool.open()
    yield
    await pool.close()


app = FastAPI(title="StatusPulse backend", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=CORS_ORIGINS,
    allow_methods=["*"],
    allow_headers=["*"],
)


# Format d'erreur du contrat (API.md) : {"error": "message"}
@app.exception_handler(StarletteHTTPException)
async def http_error_handler(_, exc: StarletteHTTPException):
    return JSONResponse(
        status_code=exc.status_code,
        content={"error": str(exc.detail)},
        headers=exc.headers,
    )


@app.exception_handler(RequestValidationError)
async def validation_error_handler(_, exc: RequestValidationError):
    first = exc.errors()[0]
    field = ".".join(str(p) for p in first["loc"] if p != "body")
    return JSONResponse(
        status_code=400,
        content={"error": f"invalid data: {field}: {first['msg']}"},
    )


class ServiceCreate(BaseModel):
    name: str = Field(
        min_length=1,
        max_length=100,
        pattern=r"^[^\x00]+$",
    )
    current_status: ServiceStatus = "UP"


class IncidentCreate(BaseModel):
    service_id: int = Field(strict=True)
    title: str = Field(
        min_length=1,
        max_length=200,
        pattern=r"^[^\x00]+$",
    )
    severity: Severity


async def refresh_service_status(cur, service_id) -> dict:
    """Recalcule current_status d'un service à partir de ses incidents actifs."""
    await cur.execute(
        "SELECT severity FROM incidents WHERE service_id = %s AND status = %s",
        (service_id, INCIDENT_ACTIVE),
    )
    rows = await cur.fetchall()
    new_status = compute_status([r["severity"] for r in rows])
    await cur.execute(
        "UPDATE services SET current_status = %s, updated_at = now() "
        "WHERE id = %s RETURNING *",
        (new_status, service_id),
    )
    return await cur.fetchone()


@app.get(
    "/health",
    responses={
        503: {"description": "Database unavailable"},
    },
)
async def health():
    try:
        async with pool.connection() as conn:
            await conn.execute("SELECT 1")
    except (psycopg.Error, PoolTimeout):
        raise HTTPException(
            status_code=503,
            detail="database unavailable",
        ) from None
    return {"status": "ok"}


@app.get("/services")
async def list_services():
    async with pool.connection() as conn:
        cur = await conn.execute("SELECT * FROM services ORDER BY name")
        return await cur.fetchall()


@app.post(
    "/services",
    status_code=201,
    responses={
        400: {"description": "Invalid data"},
    },
)
async def create_service(body: ServiceCreate):
    async with pool.connection() as conn:
        cur = await conn.execute(
            "INSERT INTO services (name, current_status) VALUES (%s, %s) "
            "RETURNING *",
            (body.name, body.current_status),
        )
        return await cur.fetchone()


@app.get(
    "/incidents",
    responses={
        400: {"description": "Invalid query parameter"},
    },
)
async def list_incidents(service_id: int | None = None):
    query = "SELECT * FROM incidents"
    params: list = []
    if service_id is not None:
        query += " WHERE service_id = %s"
        params.append(service_id)
    query += " ORDER BY created_at DESC, id DESC"
    async with pool.connection() as conn:
        cur = await conn.execute(query, params or None)
        return await cur.fetchall()


@app.post(
    "/incidents",
    status_code=201,
    responses={
        400: {"description": "Invalid data"},
        404: {"description": "Service not found"},
    },
)
async def create_incident(body: IncidentCreate):
    async with pool.connection() as conn, conn.cursor() as cur:
            await cur.execute(
                "SELECT id FROM services WHERE id = %s FOR UPDATE",
                (body.service_id,),
            )
            if await cur.fetchone() is None:
                raise HTTPException(status_code=404, detail="service not found")
            await cur.execute(
                "INSERT INTO incidents (service_id, title, severity, status) "
                "VALUES (%s, %s, %s, %s) RETURNING *",
                (body.service_id, body.title, body.severity, INCIDENT_ACTIVE),
            )
            incident = cast(dict[str, Any], await cur.fetchone())
            service = await refresh_service_status(cur, body.service_id)
    return {**incident, "service_status": service["current_status"]}


@app.patch(
    "/incidents/{incident_id}/resolve",
    responses={
        400: {"description": "Invalid incident ID"},
        409: {"description": "Incident already resolved"},
        404: {"description": "Incident not found"},
    },
)
async def resolve_incident(incident_id: int):
    async with pool.connection() as conn, conn.cursor() as cur:
            await cur.execute(
                "SELECT * FROM incidents WHERE id = %s FOR UPDATE", (incident_id,)
            )
            incident = cast(dict[str, Any] | None, await cur.fetchone())
            if incident is None:
                raise HTTPException(status_code=404, detail="incident not found")
            if incident["status"] == INCIDENT_RESOLVED:
                raise HTTPException(status_code=409, detail="incident already resolved")
            await cur.execute(
                "UPDATE incidents SET status = %s, resolved_at = now() "
                "WHERE id = %s RETURNING *",
                (INCIDENT_RESOLVED, incident_id),
            )
            incident = cast(dict[str, Any], await cur.fetchone())
            service = await refresh_service_status(cur, incident["service_id"])
    return {**incident, "service_status": service["current_status"]}

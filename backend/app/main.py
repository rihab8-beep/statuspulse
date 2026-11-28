import os
from contextlib import asynccontextmanager
from typing import Literal, Optional

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from psycopg.rows import dict_row
from psycopg_pool import AsyncConnectionPool
from pydantic import BaseModel, Field

DATABASE_URL = os.environ["DATABASE_URL"]
CORS_ORIGINS = [o.strip() for o in os.getenv("CORS_ORIGIN", "*").split(",")]

pool = AsyncConnectionPool(
    DATABASE_URL, open=False, kwargs={"row_factory": dict_row}
)


@asynccontextmanager
async def lifespan(_: FastAPI):
    await pool.open()
    yield
    await pool.close()


app = FastAPI(title="StatusPulse incident-api", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=CORS_ORIGINS,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
async def health():
    try:
        async with pool.connection() as conn:
            await conn.execute("SELECT 1")
    except Exception:
        raise HTTPException(status_code=503, detail="database unavailable")
    return {"status": "ok"}
ServiceStatus = Literal["UP", "DEGRADED", "DOWN"]


class ServiceCreate(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    current_status: ServiceStatus = "UP"


@app.get("/services")
async def list_services():
    async with pool.connection() as conn:
        cur = await conn.execute("SELECT * FROM services ORDER BY name")
        return await cur.fetchall()


@app.post("/services", status_code=201)
async def create_service(body: ServiceCreate):
    async with pool.connection() as conn:
        cur = await conn.execute(
            "INSERT INTO services (name, current_status) VALUES (%s, %s) "
            "RETURNING *",
            (body.name, body.current_status),
        )
        return await cur.fetchone()
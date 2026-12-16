
import os
import sys
from pathlib import Path

import psycopg
import pytest
from fastapi.testclient import TestClient
from psycopg.conninfo import conninfo_to_dict

BACKEND_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(BACKEND_DIR))

TEST_DATABASE_URL = os.environ.get("TEST_DATABASE_URL")

if not TEST_DATABASE_URL:
    raise RuntimeError(
        "TEST_DATABASE_URL doit pointer vers statuspulse_test."
    )

database_name = conninfo_to_dict(TEST_DATABASE_URL).get("dbname")

if database_name != "statuspulse_test":
    raise RuntimeError(
        f"Base interdite pour les tests : {database_name}"
    )

os.environ["DATABASE_URL"] = TEST_DATABASE_URL

from app.main import app


@pytest.fixture(scope="session")
def client():
    # Un seul TestClient pour toute la session pytest.
    with TestClient(app) as test_client:
        yield test_client


@pytest.fixture(autouse=True)
def clean_test_database():
    # Nettoyer uniquement la base réservée aux tests.
    with psycopg.connect(TEST_DATABASE_URL) as conn:
        conn.execute(
            "TRUNCATE TABLE incidents, services "
            "RESTART IDENTITY CASCADE"
        )


@pytest.fixture
def service_id(client):
    response = client.post(
        "/services",
        json={"name": "Service de test"},
    )
    assert response.status_code == 201
    return response.json()["id"]


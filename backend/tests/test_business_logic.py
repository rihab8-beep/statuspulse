import os
import sys
from pathlib import Path

# Ajouter le dossier backend au chemin Python.
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

# Définir DATABASE_URL avant d'importer main.py.
os.environ.setdefault(
    "DATABASE_URL",
    "postgresql://test:test@localhost:5432/test"
)

from app.main import compute_status


def test_no_incidents_returns_up():
    assert compute_status([]) == "UP"


def test_minor_incident_returns_degraded():
    assert compute_status(["minor"]) == "DEGRADED"


def test_major_incident_returns_down():
    assert compute_status(["major"]) == "DOWN"


def test_critical_incident_returns_down():
    assert compute_status(["critical"]) == "DOWN"


def test_worst_incident_determines_service_status():
    assert compute_status(["minor", "major"]) == "DOWN"


def test_resolved_incidents_are_not_included():
    assert compute_status([]) == "UP"


def test_unknown_severity_returns_degraded():
    assert compute_status(["unknown"]) == "DEGRADED"


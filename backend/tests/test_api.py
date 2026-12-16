def test_health_returns_ok(client):
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_list_services(client, service_id):
    response = client.get("/services")

    assert response.status_code == 200
    assert len(response.json()) == 1
    assert response.json()[0]["id"] == service_id


def test_create_service(client):
    response = client.post(
        "/services",
        json={"name": "Paiement"},
    )

    assert response.status_code == 201
    assert response.json()["name"] == "Paiement"
    assert response.json()["current_status"] == "UP"


def test_create_service_invalid_data(client):
    response = client.post(
        "/services",
        json={"name": ""},
    )

    assert response.status_code == 400
    assert "error" in response.json()


def test_list_incidents_empty(client):
    response = client.get("/incidents")

    assert response.status_code == 200
    assert response.json() == []


def test_create_minor_incident(client, service_id):
    response = client.post(
        "/incidents",
        json={
            "service_id": service_id,
            "title": "Incident mineur",
            "severity": "minor",
        },
    )

    assert response.status_code == 201
    assert response.json()["severity"] == "minor"
    assert response.json()["service_status"] == "DEGRADED"


def test_create_major_incident(client, service_id):
    response = client.post(
        "/incidents",
        json={
            "service_id": service_id,
            "title": "Incident majeur",
            "severity": "major",
        },
    )

    assert response.status_code == 201
    assert response.json()["service_status"] == "DOWN"


def test_create_incident_invalid_severity(client, service_id):
    response = client.post(
        "/incidents",
        json={
            "service_id": service_id,
            "title": "Incident invalide",
            "severity": "urgent",
        },
    )

    assert response.status_code == 400


def test_create_incident_unknown_service(client):
    response = client.post(
        "/incidents",
        json={
            "service_id": 99999,
            "title": "Incident inconnu",
            "severity": "major",
        },
    )

    assert response.status_code == 404


def test_list_incidents_filtered_by_service(client, service_id):
    client.post(
        "/incidents",
        json={
            "service_id": service_id,
            "title": "Incident de test",
            "severity": "minor",
        },
    )

    response = client.get(f"/incidents?service_id={service_id}")

    assert response.status_code == 200
    assert len(response.json()) == 1


def test_resolve_incident(client, service_id):
    incident = client.post(
        "/incidents",
        json={
            "service_id": service_id,
            "title": "Incident à résoudre",
            "severity": "major",
        },
    ).json()

    response = client.patch(
        f"/incidents/{incident['id']}/resolve"
    )

    assert response.status_code == 200
    assert response.json()["status"] == "resolved"
    assert response.json()["resolved_at"] is not None
    assert response.json()["service_status"] == "UP"


def test_resolve_already_resolved_incident(client, service_id):
    incident = client.post(
        "/incidents",
        json={
            "service_id": service_id,
            "title": "Incident déjà résolu",
            "severity": "minor",
        },
    ).json()

    client.patch(f"/incidents/{incident['id']}/resolve")
    response = client.patch(f"/incidents/{incident['id']}/resolve")

    assert response.status_code == 409


def test_resolve_unknown_incident(client):
    response = client.patch("/incidents/99999/resolve")

    assert response.status_code == 404

def test_create_incident_rejects_boolean_service_id(client):
    response = client.post(
        "/incidents",
        json={
            "service_id": True,
            "title": "Test incident",
            "severity": "critical",
        },
    )

    assert response.status_code == 400

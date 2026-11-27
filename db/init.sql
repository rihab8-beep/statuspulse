
-- ==========================================
-- StatusPulse - Database initialization
-- ==========================================

-- 1. Services table

CREATE TABLE services (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    current_status VARCHAR(10) NOT NULL DEFAULT 'UP',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT check_service_status
        CHECK (current_status IN ('UP', 'DEGRADED', 'DOWN'))
);

-- 2. Incidents table

CREATE TABLE incidents (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_id INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    severity VARCHAR(10) NOT NULL,
    status VARCHAR(10) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    resolved_at TIMESTAMPTZ,

    CONSTRAINT fk_incident_service
        FOREIGN KEY (service_id) REFERENCES services(id),

    CONSTRAINT check_incident_severity
        CHECK (severity IN ('minor', 'major', 'critical')),

    CONSTRAINT check_incident_status
        CHECK (status IN ('active', 'resolved')),

    CONSTRAINT check_resolution
        CHECK (
            (status = 'active' AND resolved_at IS NULL)
            OR
            (status = 'resolved' AND resolved_at IS NOT NULL)
        )
);

-- 3. Indexes

CREATE INDEX idx_incidents_service_id
    ON incidents(service_id);

CREATE INDEX idx_incidents_created_at
    ON incidents(created_at DESC);

-- 4. Demo data

INSERT INTO services (name)
VALUES
    ('Catalogue'),
    ('Paiement'),
    ('Livraison');


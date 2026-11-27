# StatusPulse — Database

## Technology

PostgreSQL 16 — Docker.

## Database schema

- `services`: stores services, their current status and last update date.
- `incidents`: stores incidents, severity, resolution status and timestamps.
- Relationship: One-to-Many between services and incidents.

## Initialization

The `init.sql` script creates:

- Both database tables.
- Primary and foreign keys.
- Status and severity constraints.
- Incident resolution consistency constraint.
- Indexes for incident queries.
- Three demo services: Catalogue, Paiement and Livraison.

## Docker integration

Mount `db/init.sql` into:

`/docker-entrypoint-initdb.d/init.sql`

Use a persistent Docker volume mounted at:

`/var/lib/postgresql/data`

Internal PostgreSQL port: `5432`.

The initialization script runs only when the PostgreSQL data directory is empty.

## Business logic

Service status updates and incident resolution are managed by the Backend, as defined in API.md.

## Validation

- Database initialization: PASS
- Functional SQL tests: 4/4 PASS
- Constraint tests: 5/5 PASS
- Data persistence after container recreation: PASS

Test environment: Ubuntu WSL2, Docker Desktop, PostgreSQL 16.16.

Backend integration tests are pending.

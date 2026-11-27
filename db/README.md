# StatusPulse — Database

## Technology

- PostgreSQL 16
- Docker
- SQL

## Database structure

- `services`: stores services, their current status and last update timestamp.
- `incidents`: stores incidents, severity, resolution status and timestamps.
- Relationship: One-to-Many between services and incidents.

## Files

- `Dockerfile`: builds the custom PostgreSQL image.
- `init.sql`: creates tables, constraints, indexes and demo data.
- `README.md`: database documentation.

## Docker image

Build the image from the project root:

```bash
docker build -t statuspulse-db:1.0 ./db
```

The initialization script is embedded in the image at:

`/docker-entrypoint-initdb.d/01-init.sql`

The script runs automatically when the PostgreSQL data directory is empty.

## Environment variables

| Variable | Description |
|---|---|
| POSTGRES_USER | Database user |
| POSTGRES_PASSWORD | Database password |
| POSTGRES_DB | Database name |

Credentials must be provided at runtime and must not be committed to Git.

## Docker Compose integration

- Build context: `./db`
- Dockerfile: `Dockerfile`
- Internal port: `5432`
- Persistent volume mount: `/var/lib/postgresql/data`
- Suggested service name: `db`
- Health check: `pg_isready`

Suggested backend connection URL:

`postgresql://USER:PASSWORD@db:5432/DATABASE`

No host port publishing or additional SQL bind mount is required.

## Business logic

Service status updates and incident resolution are managed by the Backend, according to API.md.

## Validation

- Database initialization: PASS
- Functional SQL tests: 4/4 PASS
- Constraint tests: 5/5 PASS
- Docker volume persistence: PASS
- Custom Docker image build: PASS
- Custom image initialization: PASS

## Test environment

- Ubuntu WSL2
- Docker Desktop
- PostgreSQL 16.16

Backend and end-to-end integration tests are pending.

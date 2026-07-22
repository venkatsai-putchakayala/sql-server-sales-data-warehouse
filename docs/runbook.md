# Local runbook

## Start the environment

From the project root:

```bash
./setup_mac.sh
```

Wait until the script reports that the SQL Server container is healthy.

## Build from scratch

```bash
./scripts/orchestration/bootstrap_warehouse.sh
```

This intentionally recreates `SalesDataWarehouse`. Do not run it against a database containing data you need to preserve.

## Reload the source files

```bash
./scripts/orchestration/run_pipeline.sh
```

This runs the Bronze and Silver full refresh without recreating the database.

## Run automated checks

```bash
./scripts/orchestration/run_tests.sh
```

A successful run ends with:

```text
All automated warehouse assertions passed.
```

## Inspect recent ETL runs

Run `sql/verify_audit.sql` in VS Code, or execute:

```sql
USE SalesDataWarehouse;
GO

SELECT TOP (20) *
FROM audit.etl_run_log
ORDER BY run_id DESC;
```

## Stop SQL Server

```bash
docker compose stop
```

The named Docker volume keeps the database files.

## Remove the environment

```bash
docker compose down
```

This removes the container but keeps the named volume.

Do not add `-v` unless you intentionally want to delete the SQL Server data volume.

## Common problems

### Docker is not running

Open Docker Desktop and wait for the engine to start, then rerun the command.

### Port 1433 is already in use

Change the host side of the port mapping in `docker-compose.yml`, for example:

```yaml
ports:
  - "14330:1433"
```

Then connect VS Code to `localhost,14330`.

### Login failed for `sa`

Check that `.env` exists and contains the same password used when the Docker volume was first initialized. Changing `.env` does not automatically change the password inside an existing SQL Server volume.

### Bulk load cannot find a CSV file

Verify that the six files exist under `datasets/source_crm` and `datasets/source_erp`. SQL Server sees that folder inside the container as `/var/opt/mssql/import`.

### Apple Silicon performance

SQL Server runs as an `amd64` Linux container. Docker Desktop uses emulation on Apple Silicon, so startup and large loads may be slower than on an x86-64 machine.

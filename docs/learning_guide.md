# Learning guide: how the project works

This guide is a file-by-file map for explaining the project in an interview.

## 1. Environment

### `docker-compose.yml`

Creates a SQL Server 2022 container, publishes port 1433, stores database files in a named volume, and mounts the local `datasets` folder as a read-only import directory.

### `setup_mac.sh`

Checks that Docker and `.env` are available, starts the container, and waits for SQL Server's health check to pass.

### `.env`

Stores the local `sa` password and optional host port. It is deliberately excluded from Git.

## 2. Database foundation

### `scripts/init_database.sql`

Recreates `SalesDataWarehouse` and creates four schemas:

- `bronze`: raw ingestion
- `silver`: cleaned records
- `gold`: analytical model
- `audit`: ETL metadata

### `scripts/audit/ddl_audit.sql`

Creates a log table that records when a load started, when it completed, whether it succeeded, and how many rows it processed.

## 3. Bronze ingestion

### `scripts/bronze/ddl_bronze.sql`

Creates six source-aligned tables. Data types are permissive because Bronze should accept the source before applying business rules.

### `scripts/bronze/proc_load_bronze.sql`

The procedure:

1. creates a `RUNNING` audit record;
2. begins a transaction;
3. truncates each Bronze table;
4. bulk-loads the six CSV files;
5. commits the transaction;
6. marks the audit record as `SUCCEEDED`.

If any file fails, the transaction rolls back, the audit record is marked `FAILED`, and `THROW` returns the original SQL error to the caller.

## 4. Silver transformation

### `scripts/silver/ddl_silver.sql`

Creates six cleaned tables. Each has a `dwh_load_date` technical column.

### `scripts/silver/proc_load_silver.sql`

This is the main transformation procedure. Important SQL techniques include:

- `ROW_NUMBER()` to keep the latest customer record;
- `TRIM()` and `UPPER()` for text cleanup;
- `CASE` for code standardization;
- `SUBSTRING()` and `REPLACE()` for identifier alignment;
- `LEAD()` and `DATEADD()` to derive product validity end dates;
- `TRY_CONVERT()` for safe date conversion;
- arithmetic validation for sales amount and price.

### `scripts/silver/create_indexes.sql`

Adds unique indexes to cleaned entity IDs and nonclustered indexes to columns used by Gold joins.

## 5. Gold model

### `scripts/gold/ddl_gold.sql`

Creates:

- `gold.dim_customers`
- `gold.dim_products`
- `gold.fact_sales`

The dimensions integrate CRM and ERP attributes. The fact view links each sales line to customer and product keys.

## 6. Orchestration

### `scripts/orchestration/bootstrap_warehouse.sh`

Runs every deployment and load script in the required order. It is intended for a clean local build.

### `scripts/orchestration/run_pipeline.sh`

Reloads Bronze and Silver without recreating the database.

### `scripts/orchestration/run_pipeline.sql`

Contains the two procedure calls and displays the most recent audit records.

## 7. Validation

### `tests/quality_checks_*.sql`

Human-readable queries that display suspicious records or distinct standardized values.

### `tests/automated_assertions.sql`

Machine-friendly rules that throw an error when a defect is found.

### `tests/expected_row_counts.sql`

Reconciles final row counts with the supplied learning dataset.

## 8. Analytics

The `analytics` queries demonstrate that the warehouse supports business questions rather than only data movement. They cover monthly revenue, product ranking, customer lifetime value, and geographic performance.

## A concise interview explanation

> I integrated six CRM and ERP CSV extracts into a SQL Server warehouse. Bronze preserves the source structure, Silver applies deduplication and standardization, and Gold exposes a customer dimension, product dimension, and sales fact view. I ran SQL Server in Docker on Apple Silicon, added transactional full-refresh procedures, ETL audit logging, automated assertions, indexes, and reusable analytical queries.

## Questions to be ready for

- Why use Bronze/Silver/Gold instead of transforming directly into reports?
- Why did you choose a full refresh?
- How does the customer deduplication work?
- How are CRM and ERP customer identifiers aligned?
- What happens when a load fails halfway through?
- Why are Gold objects views rather than physical tables?
- What would you change for incremental loading and historical dimensions?

# SQL Server Sales Data Warehouse

A portfolio-ready SQL Server data warehouse that integrates CRM and ERP CSV extracts into a layered analytical model.

I first implemented the core warehouse by following Data with Baraa's hands-on SQL data warehouse tutorial.I then adapted the project for Apple Silicon macOS using Docker Desktop, SQL Server 2022, Visual Studio Code, and Microsoft's SQL Server (mssql)extension. I also extended it with ETL audit logging, repeatable orchestration scripts, stronger validation, and analytical SQL examples.

## Project highlights

- SQL Server 2022 running in Docker on a MacBook with Apple Silicon
- Visual Studio Code with Microsoft's SQL Server (mssql) extension for
  database development, execution, and validation
- Bronze, Silver, and Gold warehouse layers
- Full-refresh ETL stored procedures with transactions and error propagation
- ETL run logging in an `audit` schema
- Automated data-quality assertions
- Gold star-schema views for customers, products, and sales
- Reproducible shell scripts for setup and pipeline execution
- Business-oriented analytical queries

## Final warehouse output

| Gold object | Purpose | Rows using the supplied dataset |
|---|---|---:|
| `gold.dim_customers` | Customer dimension enriched with ERP demographics and geography | 18,484 |
| `gold.dim_products` | Current product dimension enriched with category metadata | 295 |
| `gold.fact_sales` | Sales transaction fact view | 60,398 |

## Architecture

```mermaid
flowchart LR
    CRM[CRM CSV files] --> B[Bronze tables\nraw source structure]
    ERP[ERP CSV files] --> B
    B -->|clean, deduplicate, standardize| S[Silver tables\nvalidated business entities]
    S -->|join and model| G[Gold views\nstar schema]
    G --> C[SQL analysis and reporting]
    B -. run metrics .-> A[(Audit logs)]
    S -. run metrics .-> A
```

### Layer responsibilities

- **Bronze** preserves the source columns and loads all six CSV files with minimal change.
- **Silver** removes duplicates, trims text, standardizes codes, validates dates, and repairs inconsistent sales values.
- **Gold** combines CRM and ERP data into two dimensions and one fact view for reporting.
- **Audit** records pipeline status, duration, processed rows, and error details.

## Technology

- SQL Server 2022 Developer Edition
- T-SQL
- Docker Desktop 
- Visual Studio Code with the Microsoft MSSQL extension
- Bash for repeatable setup and execution
- Python

## Repository structure

```text
.
├── analytics/                         # Portfolio analysis queries
├── datasets/                          # CRM and ERP CSV extracts
├── docs/                              # Architecture, rules, catalog, and runbook
├── scripts/
│   ├── audit/                         # ETL audit objects
│   ├── bronze/                        # Raw tables and ingestion procedure
│   ├── silver/                        # Clean tables, transformations, and indexes
│   ├── gold/                          # Final dimension and fact views
│   ├── orchestration/                 # Bootstrap and repeatable pipeline scripts
│   └── init_database.sql              # Database and schema creation
├── sql/                               # Environment and result verification
├── tests/                             # Exploratory checks and automated assertions
├── docker-compose.yml
├── setup_mac.sh
├── .env.example
├── NOTICE.md
└── LICENSE
```

## Quick start on Apple Silicon macOS

### 1. Install prerequisites

- Docker Desktop for Apple Silicon
- Visual Studio Code
- Microsoft **SQL Server (mssql)** extension for VS Code

### 2. Create the local password file

```bash
cp .env.example .env
```

Open `.env` and replace the example value with a strong local SQL Server password. The `.env` file is ignored by Git and must never be committed.

### 3. Start SQL Server

```bash
chmod +x setup_mac.sh scripts/orchestration/*.sh
./setup_mac.sh
```

Connection details:

```text
Server: localhost,1433
Authentication: SQL Login
User: sa
Database: `master` before bootstrap; `SalesDataWarehouse` after bootstrap
Trust server certificate: Yes
```

### 4. Build and load the warehouse

```bash
./scripts/orchestration/bootstrap_warehouse.sh
```

This command creates the database, deploys all objects, loads Bronze and Silver, creates Gold views, builds indexes, and runs a smoke test.

### 5. Reload data later

```bash
./scripts/orchestration/run_pipeline.sh
```

The reload performs a full refresh of Bronze and Silver and records both runs in `audit.etl_run_log`.

## Manual SQL execution order

The scripts can also be run from VS Code in this order:

1. `scripts/init_database.sql`
2. `scripts/audit/ddl_audit.sql`
3. `scripts/bronze/ddl_bronze.sql`
4. `scripts/bronze/proc_load_bronze.sql`
5. `scripts/silver/ddl_silver.sql`
6. `scripts/silver/proc_load_silver.sql`
7. `scripts/orchestration/run_pipeline.sql`
8. `scripts/silver/create_indexes.sql`
9. `scripts/gold/ddl_gold.sql`
10. `tests/automated_assertions.sql`

## Important transformations

Examples of Silver-layer logic include:

- keeping the newest customer record for each customer ID
- trimming first and last names
- converting marital and gender codes into readable values
- separating product category IDs from product numbers
- deriving product end dates with a window function
- converting integer dates in `YYYYMMDD` format into SQL `DATE` values
- recalculating invalid sales amounts and unit prices
- removing ERP identifier prefixes and separators before joining systems
- standardizing country names and missing values

A complete rule-by-rule explanation is available in [`docs/transformation_rules.md`](docs/transformation_rules.md).

## Data quality

The project contains two forms of validation:

- **Exploratory checks** return suspicious records for manual review.
- **Automated assertions** use `THROW` so a failed rule stops automated execution.

Run the automated checks with:

```bash
./scripts/orchestration/run_tests.sh
```

## Analytical queries

The `analytics` folder includes examples for:

- overall and monthly sales trends
- category and product performance
- customer lifetime value and customer segments

These queries use only the Gold layer, which keeps reporting logic separate from ETL logic.

## Design decisions and limitations

- The warehouse uses a **full refresh** rather than incremental loading.
- Gold objects are views, so no separate Gold load is required.
- `ROW_NUMBER()` generates snapshot-oriented surrogate keys in the dimension views. A production system would normally persist dimension keys and support slowly changing dimensions.
- The supplied data is a learning dataset, not a live production source.
- SQL Server runs through `linux/amd64` emulation on Apple Silicon for local development.

More detail is available in [`docs/project_retrospective.md`](docs/project_retrospective.md).

## Attribution

This repository is an adapted and extended implementation of the following learning project:

- Data with Baraa, **SQL Data Warehouse from Scratch | Full Hands-On Data Engineering Project**
- Original repository: <https://github.com/DataWithBaraa/sql-data-warehouse-project>
- Tutorial: <https://www.youtube.com/watch?v=9GVqKuTVANE>

The original MIT copyright and license notice remain in [`LICENSE`](LICENSE). My additions include the Apple Silicon Docker workflow, audit logging, orchestration, automated assertions, rewritten documentation, and analytical queries. See [`NOTICE.md`](NOTICE.md) and [`CHANGELOG.md`](CHANGELOG.md).

## License

This project is distributed under the MIT License. See [`LICENSE`](LICENSE).

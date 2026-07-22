# Project retrospective

## Problem solved

The goal was to consolidate separate CRM and ERP CSV extracts into a SQL Server warehouse that supports consistent customer, product, and sales analysis.

## Key technical decisions

### Docker instead of a native SQL Server installation

SQL Server is not installed directly on Apple Silicon macOS. Running SQL Server 2022 in Docker created a repeatable local environment while preserving the T-SQL used by the project.

### A fixed container import path

The project directory's `datasets` folder is mounted read-only at `/var/opt/mssql/import`. This gives `BULK INSERT` a stable Linux path and removes dependence on a specific user's Mac filesystem path.

### Full-refresh processing

The dataset represents a current snapshot, so Bronze and Silver use truncate-and-reload processing. Transactions prevent a failed refresh from leaving a partially loaded layer.

### Separate raw, cleaned, and reporting concerns

The layered design keeps ingestion logic out of reporting queries. Source-specific names remain in Bronze and Silver, while Gold exposes readable business names.

## Challenges encountered

- replacing Windows-only SSMS instructions with VS Code and the MSSQL extension
- running an `amd64` SQL Server image on Apple Silicon
- making host CSV files visible inside the container
- understanding why editor warnings were different from actual SQL execution errors
- validating that every layer contained the expected number of records

## Improvements added after the guided build

- ETL run audit records
- transactional refreshes and failure rethrowing
- exact, portable Docker dataset paths
- repeatable bootstrap and reload commands
- automated quality assertions
- indexes for Silver joins
- analytical queries and rewritten documentation

## What I would add for production

- incremental ingestion and change tracking
- persisted surrogate keys and slowly changing dimensions
- orchestration with a scheduler such as Airflow or Azure Data Factory
- role-based security and secret management
- source-to-target reconciliation metrics
- CI testing against a temporary SQL Server instance
- monitoring and alerting for failed or unusually slow loads

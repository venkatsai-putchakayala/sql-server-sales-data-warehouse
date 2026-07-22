# Changelog

## Portfolio revision — 2026

### Added

- `audit` schema and ETL run log
- transaction-safe Bronze and Silver procedures
- automated failure propagation with `THROW`
- one-command bootstrap and repeatable pipeline scripts
- automated data-quality assertions
- Silver lookup and join indexes
- three Gold-layer analytical query files
- Apple Silicon runbook and troubleshooting notes
- Mermaid-based architecture and model documentation
- `.gitignore` and `.env.example`

### Changed

- renamed the database from the generic `DataWarehouse` to `SalesDataWarehouse`
- rewrote SQL comments and project documentation in implementation-focused language
- separated procedure deployment from procedure execution
- updated Docker ingestion paths to use exact dataset filenames
- trimmed ERP category attributes during Silver loading
- renamed the Gold maintenance column to `maintenance_required`
- upgraded load timestamps to `DATETIME2(3)`

### Removed

- upstream branded PNG and PDF diagrams
- the Windows backup SQL file
- the one-time path-patching Python utility
- tutorial author biography and promotional links from the README

# Naming conventions

## General rules

- Use lowercase `snake_case` for database objects and columns.
- Keep source-system abbreviations in Bronze and Silver object names.
- Use business-readable names in Gold.
- Use `_key` for warehouse surrogate keys.
- Use the `dwh_` prefix for technical metadata columns.

## Schemas

| Schema | Responsibility |
|---|---|
| `bronze` | Raw source-aligned data |
| `silver` | Cleaned and integrated-ready data |
| `gold` | Business-facing dimensions and facts |
| `audit` | Pipeline execution metadata |

## Tables and views

- Bronze/Silver: `<source>_<source_entity>`, for example `crm_cust_info`.
- Gold dimensions: `dim_<entity>`, for example `dim_customers`.
- Gold facts: `fact_<process>`, for example `fact_sales`.
- Load procedures: `load_<layer>`, for example `load_bronze`.

## Technical columns

- `dwh_load_date`: timestamp added by the warehouse when a Silver row is inserted.
- `run_id`: identity key for an ETL execution.
- `run_status`: `RUNNING`, `SUCCEEDED`, or `FAILED`.

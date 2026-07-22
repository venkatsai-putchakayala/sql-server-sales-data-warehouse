# GitHub publishing checklist

Complete these checks before making the repository public.

## Secrets and local files

- [ ] `.env` is not present in the repository staging area.
- [ ] No password appears in SQL, shell scripts, screenshots, or documentation.
- [ ] `.DS_Store`, ZIP files, and VS Code settings are ignored.

## Attribution

- [ ] The original `LICENSE` file remains unchanged.
- [ ] `NOTICE.md` is included.
- [ ] The README describes the work as adapted and extended from a guided project.

## Functionality

- [ ] `./setup_mac.sh` starts a healthy SQL Server container.
- [ ] `./scripts/orchestration/bootstrap_warehouse.sh` completes.
- [ ] `./scripts/orchestration/run_tests.sh` completes.
- [ ] Final Gold counts are 18,484 customers, 295 products, and 60,398 sales rows for the supplied dataset.

## Presentation

- [ ] README renders correctly, including Mermaid diagrams.
- [ ] Repository description mentions SQL Server, ETL, Docker, and data modeling.
- [ ] Topics include `sql-server`, `data-warehouse`, `etl`, `docker`, `t-sql`, and `data-engineering`.
- [ ] A release or tagged version is created after the tested initial upload.

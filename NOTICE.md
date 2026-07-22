# Attribution and modification notice

This project is based on the open-source **SQL Data Warehouse Project** by Baraa Khatib Salkini (Data with Baraa):

- Original repository: https://github.com/DataWithBaraa/sql-data-warehouse-project
- Tutorial: https://www.youtube.com/watch?v=9GVqKuTVANE
- Original license: MIT License, retained in the root `LICENSE` file

The current version preserves the tutorial's source dataset, core Bronze/Silver/Gold modeling approach, source-oriented table names, and principal transformation logic.

The following work was added or substantially revised for this implementation:

- Apple Silicon Docker and VS Code setup
- portable Docker dataset paths
- ETL transaction handling and audit logging
- error rethrowing so failed loads cannot appear successful
- repeatable bootstrap, reload, and test scripts
- Silver-layer indexes
- automated assertions
- original analytical SQL queries
- rewritten README, architecture, data catalog, runbook, transformation notes, and retrospective
- removal of upstream branded diagrams and personal promotional material

The project should be described as a guided implementation that was adapted and extended, not as an entirely original architecture created without reference material.

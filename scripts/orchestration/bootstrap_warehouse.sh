#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

cat <<'MESSAGE'
WARNING: This command recreates SalesDataWarehouse from scratch.
The local database will be deleted and rebuilt.
MESSAGE

run_sql_file "scripts/init_database.sql"
run_sql_file "scripts/audit/ddl_audit.sql"
run_sql_file "scripts/bronze/ddl_bronze.sql"
run_sql_file "scripts/bronze/proc_load_bronze.sql"
run_sql_file "scripts/silver/ddl_silver.sql"
run_sql_file "scripts/silver/proc_load_silver.sql"
run_sql_file "scripts/orchestration/run_pipeline.sql"
run_sql_file "scripts/silver/create_indexes.sql"
run_sql_file "scripts/gold/ddl_gold.sql"
run_sql_file "tests/smoke_test.sql"
run_sql_file "tests/automated_assertions.sql"
run_sql_file "tests/expected_row_counts.sql"

echo
echo "Warehouse build completed successfully."

#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

run_sql_file "tests/smoke_test.sql"
run_sql_file "tests/automated_assertions.sql"
run_sql_file "tests/expected_row_counts.sql"

echo
echo "All warehouse tests completed successfully."

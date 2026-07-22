#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

run_sql_file "scripts/orchestration/run_pipeline.sql"
run_sql_file "tests/automated_assertions.sql"

echo
echo "Pipeline refresh completed successfully."

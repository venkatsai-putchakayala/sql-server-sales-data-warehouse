#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONTAINER_NAME="sql-server-sales-dwh"

cd "$PROJECT_ROOT"

if [[ ! -f .env ]]; then
  echo "ERROR: .env is missing. Run: cp .env.example .env"
  exit 1
fi

MSSQL_SA_PASSWORD="$(sed -n 's/^MSSQL_SA_PASSWORD=//p' .env | tail -n 1)"

if [[ -z "$MSSQL_SA_PASSWORD" ]]; then
  echo "ERROR: MSSQL_SA_PASSWORD is missing from .env."
  exit 1
fi

if ! docker inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
  echo "ERROR: SQL Server container is not available. Run ./setup_mac.sh first."
  exit 1
fi

run_sql_file() {
  local sql_file="$1"
  echo
  echo "Running $sql_file"
  docker exec -i \
    -e SQLCMDPASSWORD="$MSSQL_SA_PASSWORD" \
    "$CONTAINER_NAME" \
    /opt/mssql-tools18/bin/sqlcmd \
      -S localhost \
      -U sa \
      -C \
      -b \
      -I \
    < "$PROJECT_ROOT/$sql_file"
}

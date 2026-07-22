#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"

if [[ ! -f .env ]]; then
  echo "ERROR: .env is missing. Run: cp .env.example .env"
  exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: Docker is not available in Terminal. Install and open Docker Desktop."
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "ERROR: Docker Desktop is not running."
  exit 1
fi

if [[ "$(uname -m)" == "arm64" ]]; then
  echo "Apple Silicon detected. SQL Server will run through amd64 emulation."
fi

docker compose up -d

echo "Waiting for SQL Server to become healthy..."
for attempt in {1..36}; do
  status="$(docker inspect --format='{{if .State.Health}}{{.State.Health.Status}}{{else}}starting{{end}}' sql-server-sales-dwh 2>/dev/null || true)"
  if [[ "$status" == "healthy" ]]; then
    echo "SQL Server is healthy."
    docker compose ps
    exit 0
  fi
  sleep 5
done

echo "ERROR: SQL Server did not become healthy within three minutes."
echo "Review logs with: docker compose logs --tail=200 sqlserver"
exit 1

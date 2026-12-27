#!/usr/bin/env bash
# Run against an isolated Compose project; intentionally retain its volume.
set -euo pipefail
docker compose config --quiet
docker compose up --build --wait --wait-timeout 240
# Actuator's aggregate health includes the real JDBC database contributor.
docker compose exec -T api curl --fail --silent http://localhost:8080/actuator/health | \
  python3 -c 'import json,sys; assert json.load(sys.stdin)["status"] == "UP"'
docker compose exec -T postgres sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' <<'SQL'
CREATE TABLE IF NOT EXISTS infra_smoke (id integer PRIMARY KEY);
INSERT INTO infra_smoke VALUES (74) ON CONFLICT DO NOTHING;
SQL
docker compose restart postgres
docker compose up --wait --wait-timeout 180
docker compose exec -T postgres sh -c 'psql -v ON_ERROR_STOP=1 -At -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT id FROM infra_smoke WHERE id = 74"' | \
  python3 -c 'import sys; assert sys.stdin.read().strip() == "74"'
docker compose exec -T postgres sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "DROP TABLE infra_smoke"'
echo 'PASS: API/database healthy; PostgreSQL data survives restart'

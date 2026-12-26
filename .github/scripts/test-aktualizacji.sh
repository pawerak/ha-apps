#!/usr/bin/env bash
# Starts the old app on an empty database, then the new one on the same database.
# Covers startup and database migrations, not the look or the features.
# Usage: test-aktualizacji.sh OLD_IMAGE NEW_IMAGE
# DOCKER_ARGS: extra "docker run" options for AirTrail (optional).
set -euo pipefail

siec="airtrail-test-$$"
dane="$(mktemp -d)"
chmod 755 "$dane"
sprzatanie() {
  docker rm -f "$siec-app" "$siec-db" >/dev/null 2>&1 || true
  docker network rm "$siec" >/dev/null 2>&1 || true
  # Files in the data directory belong to the container user.
  docker run --rm -v "$dane:/d" postgres:17-alpine sh -c 'rm -rf /d/*' >/dev/null 2>&1 || true
  rm -rf "$dane" || true
}
trap sprzatanie EXIT

cat >"$dane/options.json" <<JSON
{
  "origin": "http://localhost:3000",
  "database_host": "$siec-db",
  "database_port": 5432,
  "database_name": "airtrail",
  "database_user": "airtrail",
  "database_password": "test",
  "postgres_admin_password": "test"
}
JSON

docker network create "$siec" >/dev/null
docker run -d --name "$siec-db" --network "$siec" -e POSTGRES_PASSWORD=test postgres:17-alpine >/dev/null

for obraz in "$1" "$2"; do
  echo "== $obraz"
  # shellcheck disable=SC2086
  docker run -d --name "$siec-app" --network "$siec" -v "$dane:/data" ${DOCKER_ARGS:-} "$obraz" >/dev/null
  ok=
  for _ in $(seq 60); do
    if docker exec "$siec-app" node -e \
      'fetch("http://localhost:3000/api/ping").then(r => process.exit(r.ok ? 0 : 1), () => process.exit(1))' 2>/dev/null; then
      ok=1
      break
    fi
    sleep 3
  done
  # The second check catches an app that responds and then exits.
  sleep 10
  docker logs "$siec-app" 2>&1 | tail -n 40
  if [[ -z "$ok" || "$(docker inspect -f '{{.State.Running}}' "$siec-app")" != true ]]; then
    echo "::error::$obraz did not start correctly."
    exit 1
  fi
  docker rm -f "$siec-app" >/dev/null
done
echo "Test passed."

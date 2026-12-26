#!/usr/bin/env bash
# Starts the old app on an empty database, then the new one on the same database.
# Covers startup and database migrations, not the look or the features.
# Usage: test-update.sh OLD_IMAGE NEW_IMAGE
# DOCKER_ARGS: extra "docker run" options for AirTrail (optional).
set -euo pipefail

network="airtrail-test-$$"
data="$(mktemp -d)"
chmod 755 "$data"
cleanup() {
  docker rm -f "$network-app" "$network-db" >/dev/null 2>&1 || true
  docker network rm "$network" >/dev/null 2>&1 || true
  # Files in the data directory belong to the container user.
  docker run --rm -v "$data:/d" postgres:17-alpine sh -c 'rm -rf /d/*' >/dev/null 2>&1 || true
  rm -rf "$data" || true
}
trap cleanup EXIT

cat >"$data/options.json" <<JSON
{
  "origin": "http://localhost:3000",
  "database_host": "$network-db",
  "database_port": 5432,
  "database_name": "airtrail",
  "database_user": "airtrail",
  "database_password": "test",
  "postgres_admin_password": "test"
}
JSON

docker network create "$network" >/dev/null
docker run -d --name "$network-db" --network "$network" -e POSTGRES_PASSWORD=test postgres:17-alpine >/dev/null

for image in "$1" "$2"; do
  echo "== $image"
  # shellcheck disable=SC2086
  docker run -d --name "$network-app" --network "$network" -v "$data:/data" ${DOCKER_ARGS:-} "$image" >/dev/null
  ok=
  for _ in $(seq 60); do
    if docker exec "$network-app" node -e \
      'fetch("http://localhost:3000/api/ping").then(r => process.exit(r.ok ? 0 : 1), () => process.exit(1))' 2>/dev/null; then
      ok=1
      break
    fi
    sleep 3
  done
  # The second check catches an app that responds and then exits.
  sleep 10
  docker logs "$network-app" 2>&1 | tail -n 40
  if [[ -z "$ok" || "$(docker inspect -f '{{.State.Running}}' "$network-app")" != true ]]; then
    echo "::error::$image did not start correctly."
    exit 1
  fi
  docker rm -f "$network-app" >/dev/null
done
echo "Test passed."

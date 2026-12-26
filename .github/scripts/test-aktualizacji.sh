#!/usr/bin/env bash
# Uruchamia stary dodatek na pustej bazie, a potem nowy na tej samej bazie.
# Sprawdza start i zmiany struktury bazy, nie wygląd ani działanie funkcji.
# Użycie: test-aktualizacji.sh OBRAZ_STARY OBRAZ_NOWY
# DOCKER_ARGS: dodatkowe opcje „docker run” dla AirTrail (opcjonalne).
set -euo pipefail

siec="airtrail-test-$$"
dane="$(mktemp -d)"
chmod 755 "$dane"
sprzatanie() {
  docker rm -f "$siec-app" "$siec-db" >/dev/null 2>&1 || true
  docker network rm "$siec" >/dev/null 2>&1 || true
  # Pliki w katalogu danych należą do użytkownika z kontenera.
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
  # Drugie sprawdzenie wyłapuje aplikację, która odpowiada i zaraz się wyłącza.
  sleep 10
  docker logs "$siec-app" 2>&1 | tail -n 40
  if [[ -z "$ok" || "$(docker inspect -f '{{.State.Running}}' "$siec-app")" != true ]]; then
    echo "::error::$obraz nie uruchomił się poprawnie."
    exit 1
  fi
  docker rm -f "$siec-app" >/dev/null
done
echo "Test zakończony poprawnie."

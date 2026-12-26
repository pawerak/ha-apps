#!/bin/sh
# prepare.mjs czyta opcje dodatku, przygotowuje bazę i wypisuje na stdout
# zmienne środowiskowe dla AirTrail. Komunikaty idą na stderr, czyli do logu.
set -e

umask 022
mkdir -p /data/uploads

exports="$(node /app/ha/prepare.mjs)"
eval "$exports"
unset exports

exec /app/bin/entrypoint.sh

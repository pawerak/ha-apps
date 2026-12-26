#!/bin/sh
# prepare.mjs reads the app options, prepares the database and prints the
# environment variables for AirTrail to stdout. Messages go to stderr (the log).
set -e

umask 022
mkdir -p /data/uploads

exports="$(node /app/ha/prepare.mjs)"
eval "$exports"
unset exports

exec /app/bin/entrypoint.sh

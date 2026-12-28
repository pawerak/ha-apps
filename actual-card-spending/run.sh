#!/bin/sh
# Runs one report at a time, so Node.js uses memory only while it works.
trap 'exit 0' TERM INT

interval="$(node -p 'JSON.parse(require("fs").readFileSync("/data/options.json", "utf8")).interval_minutes')"

while true; do
  timeout 300 node /app/report.mjs || echo "[app] ERROR: the report failed, next attempt in $interval min"
  sleep "$((interval * 60))" &
  wait $!
done

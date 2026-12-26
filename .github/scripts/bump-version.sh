#!/usr/bin/env bash
# Writes a new AirTrail version to the app files. Usage: bump-version.sh 3.17.0
set -euo pipefail

latest="$1"
current="$(sed -n 's|^FROM johly/airtrail:v||p' airtrail/Dockerfile)"

sed -i "s|^FROM johly/airtrail:v.*|FROM johly/airtrail:v$latest|" airtrail/Dockerfile
sed -i "s|^version: .*|version: \"$latest-1\"|" airtrail/config.yaml
sed -i "s|AirTrail/v${current//./\\.}/static|AirTrail/v$latest/static|" README.md airtrail/README.md

entry="## $latest-1

- AirTrail $latest ([release notes](https://github.com/johanohly/AirTrail/releases/tag/v$latest)).
"
{
  head -n 2 airtrail/CHANGELOG.md
  printf '%s\n' "$entry"
  tail -n +3 airtrail/CHANGELOG.md
} >airtrail/CHANGELOG.new
mv airtrail/CHANGELOG.new airtrail/CHANGELOG.md

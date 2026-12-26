#!/usr/bin/env bash
# Writes a new AirTrail version to the app files. Usage: zmien-wersje.sh 3.17.0
set -euo pipefail

nowa="$1"
stara="$(sed -n 's|^FROM johly/airtrail:v||p' airtrail/Dockerfile)"

sed -i "s|^FROM johly/airtrail:v.*|FROM johly/airtrail:v$nowa|" airtrail/Dockerfile
sed -i "s|^version: .*|version: \"$nowa-1\"|" airtrail/config.yaml
sed -i "s|AirTrail/v${stara//./\\.}/static|AirTrail/v$nowa/static|" README.md airtrail/README.md

wpis="## $nowa-1

- AirTrail $nowa ([release notes](https://github.com/johanohly/AirTrail/releases/tag/v$nowa)).
"
{
  head -n 2 airtrail/CHANGELOG.md
  printf '%s\n' "$wpis"
  tail -n +3 airtrail/CHANGELOG.md
} >airtrail/CHANGELOG.new
mv airtrail/CHANGELOG.new airtrail/CHANGELOG.md

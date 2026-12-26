#!/usr/bin/env bash
# Compares the version in airtrail/Dockerfile with the latest AirTrail release.
# The "nowa" output is set only when an update has to be prepared.
set -euo pipefail

stara="$(sed -n 's|^FROM johly/airtrail:v||p' airtrail/Dockerfile)"
nowa="$(gh api repos/johanohly/AirTrail/releases/latest --jq '.tag_name | ltrimstr("v")')"

for wersja in "$stara" "$nowa"; do
  if [[ ! "$wersja" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "::error::Unexpected version number: $wersja"
    exit 1
  fi
done

if [[ "$(printf '%s\n' "$stara" "$nowa" | sort -V | tail -n 1)" == "$stara" ]]; then
  echo "AirTrail $stara is up to date."
  exit 0
fi

# Closed pull requests count too, so a rejected version is not proposed again.
ile="$(gh api -X GET "repos/$GITHUB_REPOSITORY/pulls" -f state=all \
  -f head="${GITHUB_REPOSITORY_OWNER}:airtrail/$nowa" --jq length)"
if [[ "$ile" != 0 ]]; then
  echo "A pull request for AirTrail $nowa already exists."
  exit 0
fi

# The image reaches Docker Hub a little later than the release reaches GitHub.
obraz="$(docker manifest inspect "johly/airtrail:v$nowa" || true)"
for arch in amd64 arm64; do
  if ! jq -e --arg a "$arch" 'any(.manifests[]?; .platform.architecture == $a)' <<<"$obraz" >/dev/null; then
    echo "::notice::The AirTrail $nowa image ($arch) is not ready yet. Trying again tomorrow."
    exit 0
  fi
done

echo "New release: $stara -> $nowa"
{
  echo "stara=$stara"
  echo "nowa=$nowa"
} >>"$GITHUB_OUTPUT"

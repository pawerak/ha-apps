#!/usr/bin/env bash
# Compares the version in airtrail/Dockerfile with the latest AirTrail release.
# The "latest" output is set only when an update has to be prepared.
set -euo pipefail

current="$(sed -n 's|^FROM johly/airtrail:v||p' airtrail/Dockerfile)"
latest="$(gh api repos/johanohly/AirTrail/releases/latest --jq '.tag_name | ltrimstr("v")')"

for version in "$current" "$latest"; do
  if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "::error::Unexpected version number: $version"
    exit 1
  fi
done

if [[ "$(printf '%s\n' "$current" "$latest" | sort -V | tail -n 1)" == "$current" ]]; then
  echo "AirTrail $current is up to date."
  exit 0
fi

# Closed pull requests count too, so a rejected version is not proposed again.
count="$(gh api -X GET "repos/$GITHUB_REPOSITORY/pulls" -f state=all \
  -f head="${GITHUB_REPOSITORY_OWNER}:airtrail/$latest" --jq length)"
if [[ "$count" != 0 ]]; then
  echo "A pull request for AirTrail $latest already exists."
  exit 0
fi

# The image reaches Docker Hub a little later than the release reaches GitHub.
image="$(docker manifest inspect "johly/airtrail:v$latest" || true)"
for arch in amd64 arm64; do
  if ! jq -e --arg a "$arch" 'any(.manifests[]?; .platform.architecture == $a)' <<<"$image" >/dev/null; then
    echo "::notice::The AirTrail $latest image ($arch) is not ready yet. Trying again tomorrow."
    exit 0
  fi
done

echo "New release: $current -> $latest"
{
  echo "current=$current"
  echo "latest=$latest"
} >>"$GITHUB_OUTPUT"

#!/usr/bin/env bash
# Porównuje wersję z airtrail/Dockerfile z najnowszym wydaniem AirTrail.
# Wynik „nowa” jest ustawiany tylko wtedy, gdy trzeba przygotować zmianę.
set -euo pipefail

stara="$(sed -n 's|^FROM johly/airtrail:v||p' airtrail/Dockerfile)"
nowa="$(gh api repos/johanohly/AirTrail/releases/latest --jq '.tag_name | ltrimstr("v")')"

for wersja in "$stara" "$nowa"; do
  if [[ ! "$wersja" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "::error::Nieoczekiwany numer wersji: $wersja"
    exit 1
  fi
done

if [[ "$(printf '%s\n' "$stara" "$nowa" | sort -V | tail -n 1)" == "$stara" ]]; then
  echo "AirTrail $stara jest aktualny."
  exit 0
fi

# Także zamknięty pull request, żeby nie proponować odrzuconej wersji ponownie.
ile="$(gh api -X GET "repos/$GITHUB_REPOSITORY/pulls" -f state=all \
  -f head="${GITHUB_REPOSITORY_OWNER}:airtrail/$nowa" --jq length)"
if [[ "$ile" != 0 ]]; then
  echo "Pull request dla AirTrail $nowa już istnieje."
  exit 0
fi

# Obraz pojawia się na Docker Hub trochę później niż wydanie na GitHubie.
obraz="$(docker manifest inspect "johly/airtrail:v$nowa" || true)"
for arch in amd64 arm64; do
  if ! jq -e --arg a "$arch" 'any(.manifests[]?; .platform.architecture == $a)' <<<"$obraz" >/dev/null; then
    echo "::notice::Obraz AirTrail $nowa ($arch) nie jest jeszcze gotowy. Spróbuję jutro."
    exit 0
  fi
done

echo "Nowe wydanie: $stara -> $nowa"
{
  echo "stara=$stara"
  echo "nowa=$nowa"
} >>"$GITHUB_OUTPUT"

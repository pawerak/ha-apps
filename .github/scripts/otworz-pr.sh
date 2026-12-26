#!/usr/bin/env bash
# Zapisuje zmianę na gałęzi airtrail/WERSJA i otwiera pull request.
set -euo pipefail

if [[ "$TEST" == success ]]; then
  wynik="✅ Test aktualizacji z $STARA do $NOWA przeszedł: dodatek startuje na bazie z poprzedniej wersji."
else
  wynik="❌ **Test aktualizacji nie przeszedł. Nie zatwierdzaj tej zmiany** bez sprawdzenia przyczyny."
fi

galaz="airtrail/$NOWA"
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git checkout -b "$galaz"
git add airtrail README.md
git commit -m "feat: AirTrail $NOWA"
# Gałąź może zostać po przebiegu, w którym nie udało się otworzyć pull requesta.
git push --force origin "$galaz"

gh pr create --base main --head "$galaz" --title "AirTrail $NOWA" --body "$(
  cat <<OPIS
Nowe wydanie AirTrail: $STARA → $NOWA.

$wynik [Przebieg testu]($PRZEBIEG)

**Przed zatwierdzeniem** przeczytaj [listę zmian](https://github.com/johanohly/AirTrail/releases/tag/v$NOWA) i [wszystkie zmiany od $STARA](https://github.com/johanohly/AirTrail/compare/v$STARA...v$NOWA).

**Po zatwierdzeniu** Home Assistant pokaże przycisk „Aktualizuj”. Przed kliknięciem zrób kopię dodatku PostgreSQL.

Zamknięcie bez zatwierdzenia pomija tę wersję.
OPIS
)"

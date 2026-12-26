#!/usr/bin/env bash
# Commits the change to the airtrail/VERSION branch and opens a pull request.
set -euo pipefail

if [[ "$TEST" == success ]]; then
  wynik="✅ The update test from $STARA to $NOWA passed: the app starts on a database from the previous version."
else
  wynik="❌ **The update test failed. Do not merge this change** before checking why."
fi

galaz="airtrail/$NOWA"
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git checkout -b "$galaz"
git add airtrail README.md
git commit -m "feat: AirTrail $NOWA"
# The branch may be left over from a run that failed to open the pull request.
git push --force origin "$galaz"

adres="$(gh pr create --base main --head "$galaz" --title "AirTrail $NOWA" --body "$(
  cat <<OPIS
New AirTrail release: $STARA → $NOWA.

$wynik [Test run]($PRZEBIEG)

**Before merging**, read the [release notes](https://github.com/johanohly/AirTrail/releases/tag/v$NOWA) and [all changes since $STARA](https://github.com/johanohly/AirTrail/compare/v$STARA...v$NOWA).

**After merging**, Home Assistant shows an "Update" button. Back up the PostgreSQL app before clicking it.

Closing this without merging skips this version.
OPIS
)")"
echo "$adres"

# Assigning the owner makes GitHub notify them about the pull request.
gh api -X POST "repos/$GITHUB_REPOSITORY/issues/${adres##*/}/assignees" \
  -f "assignees[]=$GITHUB_REPOSITORY_OWNER" --silent ||
  echo "::warning::Could not assign the pull request to $GITHUB_REPOSITORY_OWNER."

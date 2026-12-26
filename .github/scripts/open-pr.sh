#!/usr/bin/env bash
# Commits the change to the airtrail/VERSION branch and opens a pull request.
set -euo pipefail

if [[ "$TEST_RESULT" == success ]]; then
  result="✅ The update test from $CURRENT to $LATEST passed: the app starts on a database from the previous version."
else
  result="❌ **The update test failed. Do not merge this change** before checking why."
fi

branch="airtrail/$LATEST"
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git checkout -b "$branch"
git add airtrail README.md
git commit -m "feat: AirTrail $LATEST"
# The branch may be left over from a run that failed to open the pull request.
git push --force origin "$branch"

url="$(gh pr create --base main --head "$branch" --title "AirTrail $LATEST" --body "$(
  cat <<BODY
New AirTrail release: $CURRENT → $LATEST.

$result [Test run]($RUN_URL)

**Before merging**, read the [release notes](https://github.com/johanohly/AirTrail/releases/tag/v$LATEST) and [all changes since $CURRENT](https://github.com/johanohly/AirTrail/compare/v$CURRENT...v$LATEST).

**After merging**, Home Assistant shows an "Update" button. Back up the PostgreSQL app before clicking it.

Closing this without merging skips this version.
BODY
)")"
echo "$url"

# Assigning the owner makes GitHub notify them about the pull request.
gh api -X POST "repos/$GITHUB_REPOSITORY/issues/${url##*/}/assignees" \
  -f "assignees[]=$GITHUB_REPOSITORY_OWNER" --silent ||
  echo "::warning::Could not assign the pull request to $GITHUB_REPOSITORY_OWNER."

#!/usr/bin/env bash
# Exit 0 when <tag> is the newest published (not pre-, not draft) server
# release, so the stable tag may point at it. Asked right before stable moves,
# also in a rerun: a newer release may have shipped since the run started.
#
#   .github/scripts/is-newest.sh <tag>   (needs GH_TOKEN, GITHUB_REPOSITORY)
set -euo pipefail
newest="$(gh api --paginate "repos/$GITHUB_REPOSITORY/releases" \
  --jq '.[] | select(.prerelease | not) | select(.draft | not) | .tag_name' \
  | grep -E '^server-v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)"
if [ "$newest" = "$1" ]; then exit 0; fi
echo "::notice::$1 is not the newest server release ($newest): stable stays"
exit 1

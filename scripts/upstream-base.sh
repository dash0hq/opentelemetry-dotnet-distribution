#!/usr/bin/env bash
# Prints, as Markdown, the open-telemetry/opentelemetry-dotnet-instrumentation commit a
# dash0hq/opentelemetry-dotnet-instrumentation commit is based on, relative to the nearest
# upstream release, e.g.
#   [`v1.16.0`](...) plus 121 commits ([`a98e7315`](...))
#   [`v1.17.0`](...) ([`0123abcd`](...))         when the base is the release itself
# Used for CHANGELOG.md (prepare-changelog.sh) and the release notes (release.yml), so both
# say the same thing, hotfix releases included.
#
#   scripts/upstream-base.sh <instrumentation-dir> <sha>
#
# <instrumentation-dir> is a full-history clone (blobless is fine) of the Dash0 repo.
set -euo pipefail

dir="$1"
sha="$2"
upstream_repo="https://github.com/open-telemetry/opentelemetry-dotnet-instrumentation"

git -C "$dir" fetch --quiet --tags "$upstream_repo.git" main
base=$(git -C "$dir" merge-base FETCH_HEAD "$sha")
commit="([\`${base:0:8}\`]($upstream_repo/commit/$base))"

if tag=$(git -C "$dir" describe --tags --abbrev=0 --match 'v*' "$base" 2>/dev/null); then
  count=$(git -C "$dir" rev-list --count "$tag..$base")
  extra=""
  if [ "$count" -gt 0 ]; then
    extra=" plus $count commits"
  fi
  echo "[\`$tag\`]($upstream_repo/releases/tag/$tag)$extra $commit"
else
  echo "$commit"
fi

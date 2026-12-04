#!/usr/bin/env bash
# Compiles CHANGELOG.md for a release. Run by prepare-release.yml from the repo root.
#
#   scripts/prepare-changelog.sh <version> <old-sha> <new-sha> <instrumentation-dir>
#
# <old-sha> and <new-sha> are the dash0hq/opentelemetry-dotnet-instrumentation commits
# pinned by the previous release and by this one (.upstream-ref); <instrumentation-dir>
# is a full-history clone of that repo.
#
# 1. Copies the instrumentation's .chloggen entries at <new-sha> into .chloggen/,
#    skipping any that are identical at <old-sha>: those were in the previous release,
#    and are only still there if its dash0-clear-changelog PR wasn't merged.
#    Copies get a "fork-" file name and a "fork:" component, so summary.tmpl links
#    their PR numbers to the instrumentation repo.
# 2. Runs chloggen, which writes the new section and deletes all pending entries.
# 3. Adds the upstream OpenTelemetry commit the release is based on under the heading.
set -euo pipefail

version="$1"
old_sha="$2"
new_sha="$3"
dir="$4"

while read -r _ _ blob path; do
  case "$path" in
    *.yaml) ;;
    *) continue ;;
  esac
  name=$(basename "$path")
  if [ "$name" = TEMPLATE.yaml ] || [ "$name" = config.yaml ]; then
    continue
  fi
  if [ -n "$old_sha" ] && [ "$(git -C "$dir" rev-parse -q --verify "$old_sha:$path" || true)" = "$blob" ]; then
    echo "Skipping $path: already in the previous release"
    continue
  fi
  git -C "$dir" show "$blob" \
    | sed -E "s/^component:[[:space:]]*[\"']?([^\"']*)[\"']?[[:space:]]*$/component: \"fork:\1\"/" \
    > ".chloggen/fork-$name"
  echo "Copied $path"
done < <(git -C "$dir" ls-tree "$new_sha" .chloggen/)

line="Upstream base: $("$(dirname "$0")/upstream-base.sh" "$dir" "$new_sha")."

heading="$version - $(date -u +%Y-%m-%d)"
make chlog-update VERSION="$heading"

awk -v h="## $heading" -v l="$line" '{ print } $0 == h && !done { print ""; print l; done = 1 }' \
  CHANGELOG.md > CHANGELOG.md.tmp
mv CHANGELOG.md.tmp CHANGELOG.md

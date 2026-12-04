# Changelog entries

[CHANGELOG.md](../CHANGELOG.md) is generated from `.yaml` entry files by
[chloggen](https://github.com/open-telemetry/opentelemetry-go-build-tools/tree/main/chloggen),
the same way as in the other Dash0 distributions. Don't edit it by hand.

Entries come from two repos:

- **This repo:** changes to packaging, archives and the build, added in this
  directory.
- **[opentelemetry-dotnet-instrumentation](https://github.com/dash0hq/opentelemetry-dotnet-instrumentation):**
  changes to the agent itself, added in that repo's `.chloggen/` (see its
  README).

The `make` targets below need [Go](https://go.dev/doc/install).

## Adding an entry

Every PR with a change users can see adds one entry:

1. `make chlog-new` creates `.chloggen/<branch-name>.yaml` from `TEMPLATE.yaml`.
2. Fill in `change_type`, `component`, `note` and `issues` (the PR number if
   there is no issue). Use `|-` for a multi-line `subtext`.
3. `make chlog-validate` checks it. `make chlog-preview` shows the next
   release section without writing anything.
4. Commit the file with the PR.

The `changelog` check fails a PR without an entry. Changes users can't see
need none: start the PR title with `chore:` or `docs:`, or add the
"Skip Changelog" label.

## At release time

`prepare-release` runs `scripts/prepare-changelog.sh`, which:

1. copies the instrumentation repo's entries at the pinned commit
   (`.upstream-ref`) here, skipping any that were in the previous release;
2. compiles all entries into a new `CHANGELOG.md` section and deletes them;
3. adds the upstream OpenTelemetry commit the release is based on.

The release PR carries the new section; `release` puts it in the GitHub
release notes. Once a release is published, `release` runs the instrumentation
repo's `dash0-clear-changelog` workflow, which opens a PR there deleting the
released entries. Merge that PR.

# CHANGELOG.md is managed with chloggen
# (https://github.com/open-telemetry/opentelemetry-go-build-tools/tree/main/chloggen),
# as in the other Dash0 distributions. chloggen is a Go tool; these targets run it
# with `go run`, so they need a Go toolchain. See .chloggen/README.md.

CHLOGGEN_VERSION = v0.31.0
CHLOGGEN = go run go.opentelemetry.io/build-tools/chloggen@$(CHLOGGEN_VERSION)
CHLOGGEN_CONFIG = .chloggen/config.yaml
FILENAME ?= $(shell git branch --show-current | tr '/' '-')

.PHONY: chlog-new chlog-validate chlog-preview chlog-update

# Create a new entry file named after the current branch.
chlog-new:
	$(CHLOGGEN) new --config $(CHLOGGEN_CONFIG) --filename $(FILENAME)

# Check that every pending entry is well-formed (what CI runs).
chlog-validate:
	$(CHLOGGEN) validate --config $(CHLOGGEN_CONFIG)

# Render the pending entries without writing anything.
chlog-preview:
	$(CHLOGGEN) update --config $(CHLOGGEN_CONFIG) --dry

# Compile the pending entries into a new CHANGELOG.md section and delete them.
# prepare-release runs this through scripts/prepare-changelog.sh.
#   make chlog-update VERSION="1.1.4 - 2026-12-04"
chlog-update:
ifndef VERSION
	$(error VERSION is required, e.g. make chlog-update VERSION="1.1.4 - 2026-12-04")
endif
	$(CHLOGGEN) update --config $(CHLOGGEN_CONFIG) --version "$(VERSION)"

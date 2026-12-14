# Make targets for the SBOM policy generator service.
#
# Adapted from the org-standard Makefile layout (see service-mqtt), but
# trimmed to what actually exists in this repo: there is currently no
# application code, Dockerfile, or horizon/ service definition here
# (only README.md and MAINTAINERS.md), so docker/hzn targets from
# service-mqtt have no real paths to point at yet. The targets below act
# on the Python sources present in the tree; when the service described
# in issue #1 lands its entrypoint, point `run` (and docker/hzn targets,
# if a Dockerfile/horizon definition is added) at those real paths.

PYTHON ?= python3
PY_SOURCES := $(shell find . -name '*.py' -not -path './.git/*' -not -path '*/__pycache__/*')

.PHONY: help init build run test clean

help:
	@echo "Targets: init build run test clean"

# Initialize the development environment: python3 is required, syft is
# the scanner the future SBOM service will build on (see issue #1).
init:
	@command -v $(PYTHON) >/dev/null 2>&1 || { echo "error: $(PYTHON) not found in PATH"; exit 1; }
	@echo "python3: $$($(PYTHON) --version)"
	@command -v syft >/dev/null 2>&1 && echo "syft: $$(syft --version 2>/dev/null | head -n 1)" || echo "warning: syft not found in PATH (needed by the future SBOM scanning service, issue #1)"

# Build: byte-compile whatever Python sources exist. With no sources in
# the tree yet this only reports that fact — it does not invent files.
build:
	@if [ -n "$(PY_SOURCES)" ]; then \
		$(PYTHON) -m py_compile $(PY_SOURCES) && echo "build: compiled $(PY_SOURCES)"; \
	else \
		echo "build: no Python sources in tree yet (service entrypoint pending, issue #1)"; \
	fi

# Run: there is no service entrypoint in this repo yet, so say so
# instead of pointing at a path that does not exist.
run:
	@echo "run: no service entrypoint exists in this repo yet (see issue #1)"

# Test: byte-compile the Python sources (if any) and confirm the repo
# boilerplate files are present. No test harness exists in this repo yet.
test: build
	@test -f README.md || { echo "error: README.md missing"; exit 1; }
	@test -f MAINTAINERS.md || { echo "error: MAINTAINERS.md missing"; exit 1; }
	@echo "test: README.md and MAINTAINERS.md present"

clean:
	@find . -type d -name __pycache__ -not -path './.git/*' -prune -exec rm -rf {} +
	@echo "clean: removed __pycache__ directories"

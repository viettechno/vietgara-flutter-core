# Developer commands for vietgara_core, the shared package of the VietGara Flutter apps.
# Run `make` to list them.
# `make check` runs what CI runs (.github/workflows/ci.yml).

FLUTTER ?= flutter

.DEFAULT_GOAL := help
# `check` must run its steps in order, also under make -j.
.NOTPARALLEL:
.PHONY: help deps gen test analyze format format-check check clean

help: ## List the targets
	@echo "Targets:"
	@awk 'BEGIN {FS = ":.*## "} /^[a-z][a-z-]*:.*## / {printf "  %-14s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

deps: ## Fetch the packages (flutter pub get)
	$(FLUTTER) pub get

gen: ## Regenerate CoreLocalizations from lib/src/l10n/*.arb (flutter gen-l10n)
	$(FLUTTER) gen-l10n

test: ## Run the tests
	$(FLUTTER) test

analyze: ## Run the static analysis
	$(FLUTTER) analyze

format: ## Format the Dart code
	dart format .

format-check: ## Fail if any Dart file is not formatted (as CI does)
	dart format --output=none --set-exit-if-changed .

check: deps format-check analyze test ## Everything CI runs: pub get, format check, analyze, test

clean: ## flutter clean (build/ and .dart_tool/)
	$(FLUTTER) clean

# Absolute path, so the pinned version is used even if PATH has another golangci-lint
LINTER.BIN := $(GO.DIR)/golangci-lint

THIS.MAKEFILE := $(lastword $(MAKEFILE_LIST))
THIS.DIR := $(dir $(abspath $(THIS.MAKEFILE)))

LINT.CONFIG ?= $(THIS.DIR)../configs/golangci.yml

.PHONY: setup-lint lint lint-fix lint-clean

setup-lint:
	@$(call log.info, Setup golangci-lint started)
	@if [ "$$("$(LINTER.BIN)" version --short 2>/dev/null)" = "$(patsubst v%,%,$(GOLANGCI_LINT.VERSION))" ]; then \
		$(call log.info, golangci-lint $(GOLANGCI_LINT.VERSION) already installed); \
	else \
		curl -sSfL https://golangci-lint.run/install.sh | sh -s -- -b "$(GO.DIR)" $(GOLANGCI_LINT.VERSION); \
	fi
	@$(call log.info, Setup golangci-lint finished successfully)

lint: setup-lint
	@$(call log.info, Lint started)
	@"$(LINTER.BIN)" --config $(LINT.CONFIG) run || ( $(call log.error, Lint failed) && false )
	@$(call log.info, Lint finished successfully)

lint-fix: setup-lint
	@$(call log.info, Lint with fix started)
	@"$(LINTER.BIN)" --config $(LINT.CONFIG) run --fix || ( $(call log.error, Lint failed) && false )
	@$(call log.info, Lint with fix finished successfully)

lint-clean:
	@$(call log.info, Clean lint cache started)
	@"$(LINTER.BIN)" cache clean
	@$(call log.info, Clean lint cache finished successfully)

# What a module depends on, the indirect modules included. Both look at the
# whole module of the directory they run in, whatever SOURCE.DIR says.

# Comma separated, as SPDX names them.
LICENSES.ALLOWED ?= Apache-2.0,BSD-2-Clause,BSD-3-Clause,ISC,MIT
# The module's own packages, which may have no license yet.
LICENSES.IGNORE  ?= $(shell $(GO.BIN) list -m)

.PHONY: vuln licenses

# Only what the code reaches fails it, the standard library of the Go that runs it included.
vuln:
	@$(call log.info, Vulnerability check started)
	@$(GO.BIN) run golang.org/x/vuln/cmd/govulncheck@$(GOVULNCHECK.VERSION) ./... || ( $(call log.error, Vulnerability check failed) && false )
	@$(call log.info, Vulnerability check finished successfully)

licenses:
	@$(call log.info, License check started)
	@$(GO.BIN) run github.com/google/go-licenses/v2@$(GO_LICENSES.VERSION) check --include_tests --ignore "$(LICENSES.IGNORE)" --allowed_licenses "$(LICENSES.ALLOWED)" ./... || ( $(call log.error, License check failed) && false )
	@$(call log.info, License check finished successfully)

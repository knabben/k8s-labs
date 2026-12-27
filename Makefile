# Same checks locally and in CI. certification/ is deprecated and not linted.
SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

.PHONY: lint lint-md lint-sh

lint: lint-md lint-sh

lint-md:
	markdownlint-cli2 "**/*.md" "#certification"

# Covers tracked and new, not yet committed, scripts.
lint-sh:
	shellcheck --version | grep '^version:'
	git ls-files -z --cached --others --exclude-standard -- '*.sh' ':!certification/' \
		| xargs -0 -r -t shellcheck

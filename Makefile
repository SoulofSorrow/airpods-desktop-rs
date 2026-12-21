# Local builds and releases for AirPodsDesktop.
#
# Runs on Windows with GNU make and Git for Windows' bash on PATH (also from cmd), with Rust (rustup),
# Node.js 22 and the Visual Studio 2022 C++ build tools. On Linux, `cargo test -p apd-core` and
# `npm test` run without the Windows toolchain.
# The installer and the GitHub release are built by .github/workflows/windows.yml when a tag is pushed.

SHELL := bash
.SHELLFLAGS := -euo pipefail -c
.DEFAULT_GOAL := help

# The release chain depends on strict ordering: preflight, check, bump, tag, push.
# Nothing here benefits from parallelism, so switch it off entirely.
.NOTPARALLEL:

CARGO  ?= cargo
NPM    ?= npm
GH     ?= gh
PYTHON ?= python
UPDATER_KEY ?= $(HOME)/.tauri/airpods-desktop-rs.key
REMOTE ?= origin
RELEASE_SCRIPT := scripts/release-version.sh

# BUMP picks the component to increment when VERSION is not given explicitly.
# VERSION (vX.Y.Z) is expanded once (:=): a recursive variable would be
# recomputed after `tag` created the new tag, so `push-tag` would look for the
# next one. A version raised by hand in Cargo.toml is released as it is.
BUMP    ?= patch
VERSION := $(or $(VERSION),$(shell bash $(RELEASE_SCRIPT) next --bump $(BUMP) 2>/dev/null))

.PHONY: help install dev build test lint format check clean licenses updater-key next-version require-version wait-release \
        release-preflight bump release-notes tag push-tag release publish

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-16s %s\n", $$1, $$2}'

node_modules: package.json package-lock.json
	$(NPM) ci
	@touch node_modules

install: node_modules ## Install the frontend dependencies

dev: node_modules ## Run the app with hot reload (Windows)
	$(NPM) run tauri dev

build: node_modules ## Build the release installer (Windows) under target/release/bundle/nsis
	$(NPM) run tauri build -- --bundles nsis

test: node_modules ## Run the Rust and the frontend tests
	$(CARGO) test --workspace
	$(NPM) test

lint: node_modules ## Check formatting, clippy, types and the Python tools
	$(CARGO) fmt --all -- --check
	$(CARGO) clippy --workspace --all-targets -- -D warnings
	$(NPM) run typecheck
	@if command -v ruff >/dev/null; then ruff check tools && ruff format --check tools; \
		else echo "ruff not found, skipping the Python tools"; fi
	$(PYTHON) tools/third-party-licenses/generate.py --check

format: ## Format Rust and Python sources
	$(CARGO) fmt --all
	@if command -v ruff >/dev/null; then ruff format tools && ruff check --fix tools; fi

check: lint test ## Lint and test (same as CI)

licenses: node_modules ## Regenerate THIRD_PARTY_LICENSES.md after dependency changes
	$(PYTHON) tools/third-party-licenses/generate.py

# The updater only runs installers signed with this key. The private key stays on this machine
# and in the repository secrets; the public key goes into the UPDATER_PUBKEY variable and from
# there into every release build. Back the key file up: losing it means users of the old
# versions can no longer update automatically.
updater-key: node_modules ## Create the update signing key and store it in the GitHub settings (once)
	@if [ -e "$(UPDATER_KEY)" ]; then echo "ERROR: $(UPDATER_KEY) exists already" >&2; exit 1; fi
	@mkdir -p "$$(dirname "$(UPDATER_KEY)")"
	@read -rsp "Password for the key (empty for none): " password; echo; \
		$(NPM) run --silent tauri signer generate -- --ci -w "$(UPDATER_KEY)" -p "$$password"; \
		$(GH) secret set TAURI_SIGNING_PRIVATE_KEY < "$(UPDATER_KEY)"; \
		if [ -n "$$password" ]; then printf '%s' "$$password" | $(GH) secret set TAURI_SIGNING_PRIVATE_KEY_PASSWORD; fi; \
		$(GH) variable set UPDATER_PUBKEY < "$(UPDATER_KEY).pub"
	@echo "Key stored in $(UPDATER_KEY); secrets and the UPDATER_PUBKEY variable are set. Back the key up."

clean: ## Remove build output
	$(CARGO) clean
	rm -rf dist

next-version: ## Show the version the next release would get (BUMP=major|minor|patch)
	@echo $(VERSION)

# Guard shared by every release step. VERSION is derived automatically, so this
# only has to catch a malformed override or a failed derivation.
require-version:
	@case "$(VERSION)" in \
		v[0-9]*.[0-9]*.[0-9]*) ;; \
		*) echo "ERROR: VERSION must look like v1.2.3, got '$(VERSION)'" >&2; \
		   echo "       (run 'bash $(RELEASE_SCRIPT) next' to see why it could not be derived)" >&2; exit 1 ;; \
	esac

# Refuses before anything is written. bump commits, and a commit on top of a
# dirty tree or for a tag that already exists is awkward to undo.
release-preflight: require-version
	@if [[ -n "$$(git status --porcelain)" ]]; then \
		git status --short; \
		echo "ERROR: working tree is dirty, refusing to release" >&2; exit 1; \
	fi
	@if git rev-parse -q --verify "refs/tags/$(VERSION)" >/dev/null; then \
		echo "ERROR: tag $(VERSION) already exists" >&2; exit 1; \
	fi
	@if git ls-remote --exit-code --tags $(REMOTE) "refs/tags/$(VERSION)" >/dev/null 2>&1; then \
		echo "ERROR: tag $(VERSION) already exists on $(REMOTE)" >&2; exit 1; \
	fi
	@git symbolic-ref -q HEAD >/dev/null \
		|| { echo "ERROR: HEAD is detached, check out the release branch first" >&2; exit 1; }

# Writes VERSION into Cargo.toml, package.json and tauri.conf.json (and their
# lock files), turns [Unreleased] in CHANGELOG.md into the release section and
# commits the result as "chore: release vX.Y.Z". A version that is already in
# place commits nothing.
bump: release-preflight ## Write VERSION into the version files and the changelog and commit it
	bash $(RELEASE_SCRIPT) set $(VERSION)
	git add Cargo.toml Cargo.lock package.json package-lock.json src-tauri/tauri.conf.json CHANGELOG.md
	@if git diff --cached --quiet; then \
		echo "Version $(VERSION) is already set, nothing to commit."; \
	else \
		git commit -m "chore: release $(VERSION)"; \
	fi

release-notes: require-version ## Print the CHANGELOG section of VERSION
	@bash $(RELEASE_SCRIPT) notes $(VERSION)

# Make runs every prerequisite once, left to right: the checks pass before the
# release commit exists, and the tag lands on that commit. The installer can only
# be built on Windows CI, so the release is created by the workflow; this target
# pushes the tag and waits until that release exists with all its files.
tag: require-version release-preflight check bump ## Check, bump, tag, push and wait for the GitHub release (VERSION= or BUMP= to override)
	bash $(RELEASE_SCRIPT) check $(VERSION)
	git tag -a $(VERSION) -m "Release $(VERSION)"
	@$(MAKE) --no-print-directory push-tag VERSION=$(VERSION) \
		|| { git tag -d $(VERSION); echo "ERROR: push failed, local tag removed; the release commit stays" >&2; exit 1; }
	@$(MAKE) --no-print-directory wait-release VERSION=$(VERSION)

# Branch and tag go out in one atomic push, so the remote never gets one
# without the other. Also the retry after a failed push.
push-tag: require-version ## Push the current branch and an existing tag to origin
	@git rev-parse -q --verify "refs/tags/$(VERSION)" >/dev/null \
		|| { echo "ERROR: tag $(VERSION) does not exist. Run: make tag VERSION=$(VERSION)" >&2; exit 1; }
	@git symbolic-ref -q HEAD >/dev/null \
		|| { echo "ERROR: HEAD is detached, check out the release branch first" >&2; exit 1; }
	git push --atomic $(REMOTE) HEAD "refs/tags/$(VERSION)"

# A failed workflow leaves a tag without a release, never a release without
# its installer: the release job only runs after the build succeeded.
wait-release: require-version ## Wait for the workflow of a pushed tag and check its draft release
	@sha=$$(git rev-list -n 1 "$(VERSION)"); run=""; \
	for attempt in $$(seq 1 30); do \
		run=$$($(GH) run list --workflow windows.yml --commit "$$sha" --json databaseId,headBranch \
			--jq '[.[] | select(.headBranch == "$(VERSION)")][0].databaseId // empty'); \
		[ -n "$$run" ] && break; sleep 10; \
	done; \
	[ -n "$$run" ] || { echo "ERROR: no workflow run for $(VERSION) after 5 minutes" >&2; exit 1; }; \
	$(GH) run watch "$$run" --exit-status >/dev/null \
		|| { echo "ERROR: the release workflow failed: $$($(GH) run view "$$run" --json url --jq .url)" >&2; \
		     echo "       Fix it, then remove the tag: git push --delete $(REMOTE) $(VERSION) && git tag -d $(VERSION)" >&2; exit 1; }; \
	assets=$$($(GH) release view "$(VERSION)" --json assets --jq '.assets[].name') \
		|| { echo "ERROR: release $(VERSION) was not created" >&2; exit 1; }; \
	for pattern in 'setup\.exe$$' 'setup\.exe\.sig$$' '^latest\.json$$'; do \
		echo "$$assets" | grep -Eq "$$pattern" || { echo "ERROR: release $(VERSION) lacks a file matching $$pattern" >&2; exit 1; }; \
	done
	@echo "Draft release $(VERSION) is ready. Test the installer, then publish it (docs/Release.md)."

release: tag ## Same as tag

# The workflow creates the release as a draft with the CHANGELOG section as its
# notes. Publishing the draft stays a manual step after the installer was
# tested, see docs/Release.md.
publish: require-version ## Put the CHANGELOG section of VERSION into its GitHub release
	@$(GH) release view $(VERSION) >/dev/null \
		|| { echo "ERROR: no release $(VERSION) yet, wait for the workflow to finish" >&2; exit 1; }
	bash $(RELEASE_SCRIPT) notes $(VERSION) | $(GH) release edit $(VERSION) --notes-file -
	@echo "Release notes set. Test the installer, then publish the draft on GitHub."

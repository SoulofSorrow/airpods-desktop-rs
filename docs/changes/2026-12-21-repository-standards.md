---
date: 2026-12-21
type: docs
scope: Makefile, pre-commit, docs, contributor guidelines
files: [Makefile, .pre-commit-config.yaml, AGENTS.md, CONTRIBUTING.md, docs/README.md, docs/configuration.md, docs/operations.md, docs/Release.md, CHANGELOG.md]
breaking: false
---
# Repository standards for the new repository

## Context

The new repository `SoulofSorrow/airpods-desktop-rs` follows the maintainer's repository standard:
a tag target that ends with a complete release, documentation written for coding agents with
living topic docs, and commits without tool attribution.

## Change

- `Makefile`: `tag` now checks, bumps, tags, pushes atomically (removes the local tag when the push
  fails) and runs `wait-release`. New `wait-release`: finds the workflow run of the tag, watches it
  with `gh run watch --exit-status`, and checks that the draft release has `*setup.exe`,
  `*setup.exe.sig` and `latest.json`. `release` is an alias of `tag`. `push-tag` stays for
  retries.
- `.pre-commit-config.yaml`: installs `pre-commit` and `commit-msg` hooks
  (`default_install_hook_types`); `no-tool-attribution` rejects `Co-Authored-By:`, "generated
  with" and tool names in commit messages; `third-party-licenses` runs the license check when
  `Cargo.lock` or `package-lock.json` changes.
- `docs/configuration.md` (new): every settings key with type, default and meaning, build
  variables, repository secrets and variables, constants.
- `docs/operations.md` (new): files on the user's machine, log lines, troubleshooting, reset,
  uninstall.
- `docs/README.md`: new docs in the index, rules for writing the docs.
- `AGENTS.md`: steps before changing the repository, commit rules, licenses.
- `CONTRIBUTING.md`: hooks, topic docs, `make licenses`, license of contributions.
- `docs/Release.md`: the new `make tag` flow.

## Decisions

- The release itself is still created by the workflow: the installer can only be built and
  signed on Windows CI. `make tag` waits for it instead, so it ends with a complete draft or an
  error.
- A failed workflow keeps the tag on GitHub and prints the command to delete it; deleting it
  automatically could hide the failure.
- Publishing the draft stays manual, after testing (`docs/Testing.md`, phase R).

## Usage / Verification

```bash
make                     # help only
make -n tag VERSION=v0.8.0
pre-commit install       # pre-commit and commit-msg hooks
```

## Follow-ups

none

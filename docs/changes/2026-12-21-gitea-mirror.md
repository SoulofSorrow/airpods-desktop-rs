---
date: 2026-12-21
type: config
scope: .gitea/workflows
files: [.gitea/workflows/ci.yml, docs/Release.md, docs/README.md, CHANGELOG.md]
breaking: false
---
# Gitea mirror with its own CI workflow

## Context

The repository is also pushed to a Gitea instance. Gitea Actions runs `.gitea/workflows` when that
folder exists and then ignores `.github/workflows`. The Gitea instance has no Windows runner, so
the GitHub workflow (Windows build, NSIS installer, draft release) cannot run there.

## Change

- `.gitea/workflows/ci.yml`: one job `lint-test` on `ubuntu-latest` for pushes to `main`, tags
  `v*.*.*`, pull requests into `main` and manual runs. It runs `cargo fmt --check`,
  `cargo clippy -p apd-core -p apd-windows -D warnings`,
  `cargo check --workspace --target x86_64-pc-windows-msvc`, `npm run typecheck`, `ruff check`
  and `ruff format --check` on `tools`, the license check, `cargo test -p apd-core` and `npm test`.
- `docs/Release.md`: section "Gitea mirror".

## Decisions

- No installer and no release on Gitea: there is no Windows runner, and the updater keeps reading
  GitHub releases (`src-tauri/src/update.rs`), so a second release location would only diverge.
- `src-tauri` is not linted with clippy on Linux: it needs the Windows toolchain. `cargo check`
  for the Windows target still type-checks the whole workspace.
- Actions pinned to `actions/checkout@v4` and `actions/setup-node@v4`, which run on `act_runner`.
- ruff from its standalone installer in the version of `.pre-commit-config.yaml`; `pip --user` fails
  on images with an externally managed Python.
- The Gitea remote is named `gitea`; `origin` stays GitHub because `make tag` pushes to `origin`
  and `gh` checks the release there.

## Usage / Verification

```bash
git remote add gitea <gitea-ssh-url>
git push -u gitea main --tags
```

The workflow appears under the repository's Actions tab on Gitea.

## Follow-ups

- A Windows runner on Gitea would allow building the installer there too.

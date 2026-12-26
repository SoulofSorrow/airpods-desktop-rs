---
date: 2026-12-26
type: fix
scope: .gitea/workflows
files: [.gitea/workflows/ci.yml, AGENTS.md, docs/README.md, CHANGELOG.md]
breaking: false
---
# Gitea workflow installs llvm-rc for the Windows check

## Context

The first run on Gitea failed in the step "Lint": `cargo check --workspace --target
x86_64-pc-windows-msvc` runs the build script of `src-tauri`, which compiles the Windows resources.
On a host other than Windows `tauri-winres` calls `llvm-rc`, which the runner image lacks:
`called Result::unwrap() on an Err value: NotAttempted("llvm-rc")`.

## Change

- `.gitea/workflows/ci.yml`: new step "Set up the resource compiler" installs the package `llvm`
  with `apt-get` when `llvm-rc` is not on `PATH`; uses `sudo` only when not running as root.
- `AGENTS.md`: the Windows check on Linux needs `llvm-rc`.

## Decisions

- `src-tauri` stays in the check: it is the only step on Gitea that type-checks the app layer.
- Only `llvm` is needed, not `clang` or the Windows SDK, because nothing is linked.

## Usage / Verification

On Ubuntu 24.04 the check fails with the message above without `llvm` and passes with it; the other
commands of the workflow pass there too:

```bash
sudo apt-get install --no-install-recommends llvm
cargo check --workspace --target x86_64-pc-windows-msvc --locked
```

## Follow-ups

none

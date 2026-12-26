# Repository Guidelines

## Project Structure

AirPodsDesktop is a Windows tray app in Rust with Tauri 2 and a Vue 3 / TypeScript frontend.

| Path | Content |
| --- | --- |
| `crates/apd-core/` | Platform independent logic: advertisement parsing, state merging, trackers, presentation, quick connect state machine, taskbar geometry, settings, update selection. Fully tested. |
| `crates/apd-windows/` | Windows access through `windows-rs`: BLE watcher, paired devices, media sessions, audio endpoints and reconnect, silent stream, taskbar display, registry of the Qt version, window helpers. Compiles to nothing elsewhere. |
| `src-tauri/` | The app: device runtime thread, tray, popup and settings windows, commands, update check. |
| `src/` | Frontend: `popup/`, `settings/`, shared `components/`, `locales/` (also read by the tray). |
| `public/` | Converted animations (VP9 WebM with alpha) and stills (WebP). |
| `tools/` | One-time converters for animations and translations from the Qt version; `third-party-licenses/generate.py` writes `THIRD_PARTY_LICENSES.md`. |
| `docs/` | Documentation for contributors and agents; `docs/changes/` records every change set. |

Dependency direction: `apd-core` knows nothing about Windows or Tauri; `apd-windows` depends on
`apd-core` only; `src-tauri` ties both to the UI. Keep logic that can be tested without Windows in
`apd-core`.

## Before Changing the Repository

1. Read `docs/README.md` (index and documentation rules), then the topic docs the change touches:
   `docs/architecture.md`, `docs/configuration.md`, `docs/operations.md`, `docs/Release.md`,
   `docs/Testing.md`.
2. Make the change with tests (`crates/apd-core/tests`, `src/__tests__`).
3. Add `docs/changes/YYYY-MM-DD-<slug>.md` from the template in `docs/README.md`, update the topic
   docs and the index, add a line to `CHANGELOG.md` under `## [Unreleased]`.
4. Run `make check`.

## Commands

`make` lists all targets. The important ones: `make dev`, `make check` (what CI runs), `make build`.
On Linux, `cargo test -p apd-core`, `cargo check --target x86_64-pc-windows-msvc` and `npm test` work
without the Windows toolchain; the Windows check needs `llvm-rc` (package `llvm`).

## Coding Style

- Rust: `cargo fmt` (`rustfmt.toml`), clippy with warnings as errors. No `unwrap` outside tests;
  errors are logged with context or returned. Comments explain why, not what.
- TypeScript: strict mode, `vue-tsc` clean. Components use `<script setup lang="ts">`.
- Python tools: ruff (`ruff.toml`) and type hints.
- No emojis in code, logs or messages. Never commit secrets.

## Commits and Pull Requests

Conventional Commits in English, made by the author: no co-author trailers, no "generated with"
footers and no tool names in commit messages, pull request descriptions or release notes (the
`commit-msg` hook in `.pre-commit-config.yaml` enforces it). Each change set gets a file in
`docs/changes/` and a line in `CHANGELOG.md`. Run `make check` before pushing.

## Licenses

The project is GPL-3.0-or-later and derived from SpriteOvO/AirPodsDesktop (`NOTICE.md`). After
adding, removing or updating a Rust or npm dependency, run `make licenses` and commit
`THIRD_PARTY_LICENSES.md`; CI fails when it is out of date. Only add dependencies whose license is
compatible with GPL-3.0. Material taken from other projects is listed in `NOTICE.md`.

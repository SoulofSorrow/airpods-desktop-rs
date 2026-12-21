---
date: 2026-12-21
type: fix
scope: .github/workflows
files: [.github/workflows/windows.yml, docs/architecture.md]
breaking: false
---
# Signed release build passes the updater public key to tauri build

## Context

The first tag build (`v0.8.0`) failed after the installer was bundled:
`failed to decode pubkey: failed to convert updater pubkey: Missing comment in public key`.
With `bundle.createUpdaterArtifacts`, `tauri build` signs the installer and verifies the signature
against `plugins.updater.pubkey`. That value is `""` in `src-tauri/tauri.conf.json`, because the
app gets its key at compile time from `APD_UPDATER_PUBKEY` (`src-tauri/src/update.rs`).

## Change

- `.github/workflows/windows.yml`, step "Build installer": `updater.conf.json` now also sets
  `plugins.updater.pubkey` to the repository variable `UPDATER_PUBKEY` (via `APD_UPDATER_PUBKEY`).

## Decisions

- The key stays out of `src-tauri/tauri.conf.json`: unsigned local and pull request builds keep
  working without it, and the variable stays the single source.

## Usage / Verification

Locally with a throwaway key from `npm run tauri signer generate -- --ci -w <file> -p ""`, the
environment variables `TAURI_SIGNING_PRIVATE_KEY`, `TAURI_SIGNING_PRIVATE_KEY_PASSWORD` and
`APD_UPDATER_PUBKEY` set, and the same `updater.conf.json`, `npm run tauri build -- --bundles nsis
--ci --config updater.conf.json` writes `AirPodsDesktop_<version>_x64-setup.exe` and its `.sig`.

## Follow-ups

none

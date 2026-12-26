# Documentation Index

| File | Purpose |
| --- | --- |
| `configuration.md` | Every setting with type and default, build variables, repository secrets, constants |
| `operations.md` | Files on the user's machine, log lines, troubleshooting, reset, uninstall |
| `architecture.md` | Crates, threads, data flow, windows, quick connect, low audio latency, taskbar battery, settings file, logs and updates |
| `assets.md` | Animations, stills and translations: formats and how they were converted |
| `Release.md` | Release process with the Makefile and the CI workflow, update signing key |
| `Testing.md` | Manual tests before merging and before a release, including updates |
| `changes/` | One file per change set, named `YYYY-MM-DD-<short-slug>.md` |

Contributor conventions are in `AGENTS.md` at the repository root. Agents read this index and the
affected topic docs before changing the repository.

## Rules for these documents

Written for coding agents as the primary reader.

- Self-contained: no "as discussed", no references to chats or pull request threads.
- Exact relative paths, identifiers, settings keys, environment variables and commands in backticks.
- Lists and tables over prose; current facts in topic docs, history only in `changes/`.
- Stable headings, one topic per section.
- A change updates the affected topic doc in the same commit, so docs never contradict the code.
- Never rewrite a file in `changes/`; add a new one. Update this index when a doc is added,
  renamed or removed.
- No secrets, tokens or keys; name the secret or variable instead.

## Changes

| File | Purpose |
| --- | --- |
| `changes/2026-12-20-review-fixes.md` | Reliability fixes from a code review after v0.7.0 (Qt version) |
| `changes/2026-12-20-release-makefile.md` | Release Makefile in the shared project layout (Qt version) |
| `changes/2026-12-20-rust-tauri-rewrite.md` | Rewrite in Rust with Tauri and Vue |
| `changes/2026-12-21-remaining-features.md` | Quick Connect, low audio latency and taskbar battery |
| `changes/2026-12-21-proposed-features.md` | One-AirPod ear detection, resume limit, low battery warning, switching AirPods |
| `changes/2026-12-21-more-features.md` | Shortcuts, default output switching, microphone muting, battery history |
| `changes/2026-12-21-ear-detection-logging.md` | Correct resume message, logging for ear detection and media pausing |
| `changes/2026-12-21-ear-detection-settle.md` | Ear detection uses each pod's own in-ear bit and ignores short flips |
| `changes/2026-12-21-test-merge-guide.md` | Manual test plan and merge order |
| `changes/2026-12-21-settings-window-deadlock.md` | Settings window stayed white on Windows |
| `changes/2026-12-21-own-repository-updater.md` | Own repository, origin notice, third-party licenses, updater |
| `changes/2026-12-21-license-check-encoding.md` | License check reads cargo output as UTF-8 on Windows |
| `changes/2026-12-21-repository-standards.md` | `make tag` waits for the release, commit-msg hook, configuration and operations docs |
| `changes/2026-12-21-updater-pubkey-build.md` | Signed release build passes the updater public key to `tauri build` |
| `changes/2026-12-21-gitea-mirror.md` | Gitea mirror with a Linux lint and test workflow |
| `changes/2026-12-21-update-check-feedback.md` | Update check button shows progress and "up to date" |
| `changes/2026-12-26-gitea-llvm-rc.md` | Gitea workflow installs `llvm-rc` for the Windows check |

## Change file template

```markdown
---
date: YYYY-MM-DD
type: feature | fix | refactor | config | docs | chore
scope: <component or path>
files: [<relative/path>, ...]
breaking: false
---
# <Title>

## Context
## Change
## Decisions
## Usage / Verification
## Follow-ups
```

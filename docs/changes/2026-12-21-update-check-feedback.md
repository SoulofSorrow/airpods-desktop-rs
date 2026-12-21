---
date: 2026-12-21
type: fix
scope: src/settings, src-tauri/src/commands.rs
files: [src/settings/Settings.vue, src/locales/en.json, src/locales/de_DE.json, src-tauri/src/commands.rs, src/__tests__/SettingsUpdate.test.ts, docs/architecture.md, docs/operations.md]
breaking: false
---
# Update check button gives feedback

## Context

The button under Settings > About started a check, but when no newer release existed nothing
changed on screen and nothing was logged, so it looked broken. Draft releases are invisible to the
unauthenticated GitHub API, so before the first published release every check finds nothing.

## Change

- `src/settings/Settings.vue`: `updateCheck` (`idle`, `checking`, `current`). The button
  (`button.check-update`) reads "Check now", shows "Checking..." and is disabled while the check
  runs; afterwards "AirPodsDesktop is up to date" (`.update-status`) appears when no newer release
  was found. A failed check shows its error as before and no status.
- `src/locales/en.json`, `src/locales/de_DE.json`: `update.check`, `update.checking`,
  `update.upToDate`. The other locales fall back to English.
- `src-tauri/src/commands.rs`, `check_update`: logs `Update check: version <v> is available.`,
  `Update check: no newer release.` or `Update check failed: <error>`.
- `src/__tests__/SettingsUpdate.test.ts`: both outcomes of the button.

## Decisions

- The status stays until the next check; it is not a toast, so it is still visible after the
  window was in the background.

## Usage / Verification

```bash
npx vitest run src/__tests__/SettingsUpdate.test.ts
```

In the app: Settings > About > "Check now"; the log gets one of the lines above.

## Follow-ups

- Translate the three texts for the other 16 locales.

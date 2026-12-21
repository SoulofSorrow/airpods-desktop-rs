---
date: 2026-12-21
type: fix
scope: tools/third-party-licenses
files: [tools/third-party-licenses/generate.py]
breaking: false
---
# License check reads cargo output as UTF-8 on Windows

## Context

The first CI run failed in the license check with `UnicodeDecodeError: 'charmap' codec`: on Windows
`subprocess.run(text=True)` decodes with the ANSI code page, and `cargo metadata` contains UTF-8.

## Change

- `tools/third-party-licenses/generate.py`: `rust_packages` passes `encoding="utf-8"` to
  `subprocess.run`.

## Decisions

- Explicit encoding instead of `PYTHONUTF8=1` in the workflow: `make licenses` must work on a
  developer machine too.

## Usage / Verification

```bash
python tools/third-party-licenses/generate.py --check
```

## Follow-ups

none

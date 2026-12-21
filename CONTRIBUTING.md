# Contributing Guidelines

Before you start contributing, make sure you understand how Git works. You can learn it from
[the GitHub documentation](https://docs.github.com/en/get-started/quickstart/hello-world).

## Development

Read [docs/README.md](/docs/README.md) first; [docs/architecture.md](/docs/architecture.md) explains
how the parts fit together.

1. Install [Rust](https://rustup.rs), [Node.js 22](https://nodejs.org), the Visual Studio 2022 C++
   build tools, GNU make and Git for Windows.
2. Install the hooks once: `pip install pre-commit && pre-commit install`. This also installs the
   commit message hook, which rejects co-author trailers and "generated with" footers: commits are
   made by their author.
3. Run `make dev` to start the app with hot reload.
4. Run `make check` before you push. It runs the same checks as the CI: `cargo fmt`, `cargo clippy`
   with warnings as errors, `vue-tsc`, the Rust tests and the frontend tests.
5. Document every change in `docs/changes/` (see the template in
   [docs/README.md](/docs/README.md)), update the affected topic doc in `docs/`, and add a line
   under `## [Unreleased]` in `CHANGELOG.md`.
6. After changing dependencies, run `make licenses` and commit `THIRD_PARTY_LICENSES.md`. Only
   licenses compatible with GPL-3.0 are accepted.

## License

By contributing you agree that your contribution is licensed under GPL-3.0-or-later, like the
project and the original [AirPodsDesktop](https://github.com/SpriteOvO/AirPodsDesktop) it is based
on (see [NOTICE.md](/NOTICE.md)).

## Commit messages

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), e.g.
`fix(tray): keep the menu language after an update check`.

## Translations

The app is translated with plain JSON files in `src/locales/`, one per locale such as `de_DE.json`.
The frontend and the tray read the same files; `en.json` is the reference and the fallback.

1. Copy `src/locales/en.json` to `src/locales/<locale>.json`, e.g. `pt_BR.json`, or open an existing
   file to improve it.
2. Translate the values and keep the keys. `{0}` is replaced by a value at run time and must stay.
   An empty value falls back to English.
3. Put your name into `settings.translatorNames` if you like.
4. A new locale also needs a line in the `LOCALES` list in `src-tauri/src/i18n.rs`, so the tray knows
   it. The frontend finds new files by itself.
5. Run `make check` and [submit a PR](https://github.com/SoulofSorrow/airpods-desktop-rs/compare).

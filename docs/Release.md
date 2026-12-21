# Release Process

GitHub Actions (`.github/workflows/windows.yml`) lints, tests and builds the NSIS installer for
every push to `main`, every pull request into `main` and on demand. A tag matching `v*.*.*`
additionally creates a draft GitHub release with the installer
`AirPodsDesktop-<version>-x64-setup.exe`, its updater signature `.sig`, `latest.json` for the
updater and the `CHANGELOG.md` section as its notes. Test the draft before publishing it by hand;
the app offers a release only once it is published.

## Update signing key (once)

Run `make updater-key` on your machine with `gh` signed in. It creates
`~/.tauri/airpods-desktop-rs.key` (asks for an optional password), stores the private key and the
password as the repository secrets `TAURI_SIGNING_PRIVATE_KEY` and
`TAURI_SIGNING_PRIVATE_KEY_PASSWORD`, and the public key as the repository variable
`UPDATER_PUBKEY`. Back the key file up outside the repository. Without the key a tag build fails;
with a new key, installed versions can no longer verify updates and must be updated by hand once.

## Prepare a release

You need GNU make and Git for Windows' bash on `PATH`, plus the build tools from `README.md`.
`make` alone lists the targets.

1. Describe the changes under `## [Unreleased]` in `CHANGELOG.md` and merge them.
2. Check the version the release gets: `make next-version`. It is the last tag plus one patch
   (`BUMP=minor` or `BUMP=major`, or `VERSION=v1.2.3`). A version raised by hand in `Cargo.toml`
   and not released yet is used as it is.
3. Run `make tag` (or `make release`). It refuses a dirty tree or an existing tag, runs `make
   check`, writes the version into `Cargo.toml`, `package.json`, `src-tauri/tauri.conf.json` and
   their lock files, turns `[Unreleased]` into the release section, commits `chore: release
   vX.Y.Z`, tags it and pushes branch and tag atomically (a failed push removes the local tag).
   Then it waits for the workflow (`make wait-release`) and checks that the draft release has the
   installer, its `.sig` and `latest.json`. On any error it stops and says what to do.
4. Test the installer from the draft, then publish the draft on GitHub (as pre-release first if
   wanted). `make publish` puts the `CHANGELOG.md` section into the release again if it was edited.

`scripts/release-version.sh` does the version work: `next`, `set`, `check` and `notes`. The workflow
rejects a tag whose version differs from any of the three version files.

## Verify a release

- Install over the previous release while it runs in the tray: the installer must offer to close it.
- Start the app once with a version 0.7 still installed: the binding and the settings are taken over.
- Open the case: the popup appears without taking the focus.
- Take a pod out while media plays: playback pauses, and resumes when the pod is back.
- With the previous release installed: the update is offered and "Install now" installs it
  (`docs/Testing.md`, phase U).

## Gitea mirror

The repository is also pushed to Gitea under the remote `gitea`; `origin` stays GitHub, because
`make tag` pushes there and checks the release with `gh`. Gitea Actions runs only
`.gitea/workflows/ci.yml`: lint and tests on Linux, no installer and no release, since the Gitea
instance has no Windows runner and the updater reads GitHub releases. After a release on GitHub:

```bash
git push gitea main --tags
```

## Code signing

The installer is not signed. Windows SmartScreen warns until the release has a reputation or a
signing certificate is configured (`bundle.windows.certificateThumbprint` or `signCommand` in
`src-tauri/tauri.conf.json`, with the certificate from a secret store, never from the repository).

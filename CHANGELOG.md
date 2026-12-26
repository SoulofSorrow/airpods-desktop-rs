# Changelog

This project is a rewrite of [AirPodsDesktop](https://github.com/SpriteOvO/AirPodsDesktop) by
SpriteOvO. Changes up to v0.7.0 are described in its
[GitHub releases](https://github.com/SpriteOvO/AirPodsDesktop/releases); v0.7.1 was released in the
fork [SoulofSorrow/AirPodsDesktop](https://github.com/SoulofSorrow/AirPodsDesktop).

## [Unreleased]

### Fixed

- The Gitea workflow installs `llvm-rc`, which the check for Windows needs on Linux
  ([docs/changes/2026-12-26-gitea-llvm-rc.md](docs/changes/2026-12-26-gitea-llvm-rc.md)).

## [0.8.1] - 2026-12-21

### Fixed

- "Check now" in the settings shows that it is checking and says when the app is up to date
  ([docs/changes/2026-12-21-update-check-feedback.md](docs/changes/2026-12-21-update-check-feedback.md)).

## [0.8.0] - 2026-12-21

Details: [docs/changes/2026-12-20-rust-tauri-rewrite.md](docs/changes/2026-12-20-rust-tauri-rewrite.md),
[docs/changes/2026-12-21-remaining-features.md](docs/changes/2026-12-21-remaining-features.md),
[docs/changes/2026-12-21-proposed-features.md](docs/changes/2026-12-21-proposed-features.md),
[docs/changes/2026-12-21-more-features.md](docs/changes/2026-12-21-more-features.md),
[docs/changes/2026-12-21-ear-detection-logging.md](docs/changes/2026-12-21-ear-detection-logging.md),
[docs/changes/2026-12-21-ear-detection-settle.md](docs/changes/2026-12-21-ear-detection-settle.md),
[docs/changes/2026-12-21-own-repository-updater.md](docs/changes/2026-12-21-own-repository-updater.md),
[docs/changes/2026-12-21-repository-standards.md](docs/changes/2026-12-21-repository-standards.md),
[docs/changes/2026-12-21-license-check-encoding.md](docs/changes/2026-12-21-license-check-encoding.md)

### Added

- Gitea mirror: `.gitea/workflows/ci.yml` lints and tests on Linux
  ([docs/changes/2026-12-21-gitea-mirror.md](docs/changes/2026-12-21-gitea-mirror.md)).
- Updates: a notification when a new version is out, and "Install now" in the settings and the
  tray menu. The installer is verified against a signature before it runs. Checks every six hours.
- `NOTICE.md` with the origin of the project, and `THIRD_PARTY_LICENSES.md` with every package in
  the build and its license text; both are installed next to the program.
- Quick Connect, automatic connection on playback, low audio latency and the battery in the taskbar,
  as in version 0.7. Their settings are taken over from 0.7. Quick connect messages appear in the
  battery popup.
- Ear detection with one AirPod: playback pauses when the last worn AirPod comes out.
- A limit for resuming playback paused by ear detection (always, or within 5 to 120 minutes).
- A Windows notification once when an AirPod or the case drops to 20% or less.
- Switching between up to eight known AirPods in the settings and the tray menu.
- The supported devices in the README.
- Global keyboard shortcuts for the battery popup and quick connect.
- Switching the Windows default output to the AirPods while they are connected, and back.
- Muting the AirPods' microphone while they are off.
- A battery chart of the last 24 hours with the estimated time left.

### Fixed

- Signed release builds no longer fail with "Missing comment in public key"
  ([docs/changes/2026-12-21-updater-pubkey-build.md](docs/changes/2026-12-21-updater-pubkey-build.md)).
- The log no longer says playback was paused too long ago when nothing was paused; ear detection
  and media pausing log what they see.
- Ear detection no longer pauses and resumes several times a second, or when the case closes:
  each AirPod's own report decides whether it is in the ear, and a change counts once it held for
  one second.

### Fixed

- The settings window no longer stays white when opened from the popup or the tray menu.
- A tray click opens the popup reliably after it was dismissed by clicking elsewhere.

### Changed

- Own repository [SoulofSorrow/airpods-desktop-rs](https://github.com/SoulofSorrow/airpods-desktop-rs)
  instead of a fork; updates are looked up there.
- `make tag` pushes the tag and waits until the workflow created the draft release with the
  installer, its signature and `latest.json`.
- Rewritten in Rust with Tauri and a Vue frontend. The app no longer ships Qt and FFmpeg; the
  animations are most of its size.
- Animations are VP9 videos with transparency, 33 MB instead of 172 MB.
- Settings are stored in `%APPDATA%\com.soulofsorrow.airpodsdesktop\settings.json`. The binding
  and the settings of version 0.7 are taken over at the first start.
- The installer installs for the current user and needs no administrator rights. It does not
  replace version 0.7: start 0.8 once, then uninstall 0.7.

### Removed

- Automatic installation of updates: the app shows new versions and opens their release page.
- The Simplified and Traditional Chinese READMEs; the app translations stay.

## [0.7.1] - 2026-12-20

Details: [docs/changes/2026-12-20-review-fixes.md](docs/changes/2026-12-20-review-fixes.md)

### Fixed

- The AirPods stay bound when Bluetooth is temporarily unavailable.
- Automatic updates work for Windows user names with umlauts or other non-ASCII characters.
- Quitting no longer waits for slow network requests, and no longer races with Bluetooth events.
- The log file is limited in size.
- The low audio latency stream plays on the AirPods, also when they are not the default output.
- The battery on the taskbar returns after an Explorer restart.
- Ear detection pauses and resumes all playing media sessions.
- Several Windows users can run the application at the same time.
- The tray no longer shows "Waiting for Binding" after binding.
- "Restore Defaults" keeps the bound device.
- Downloaded installers are removed, and portable copies no longer run the installer.

### Changed

- Updated the vcpkg baseline from December 2021 to October 2026, including curl 8.23.0.

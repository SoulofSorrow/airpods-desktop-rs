# Configuration

Current state of every setting, build variable and CI secret. Source of truth for the settings:
`crates/apd-core/src/settings.rs` (`Settings`, `Default`, `sanitized`).

## Settings file

Path: `%APPDATA%\com.soulofsorrow.airpodsdesktop\settings.json`, JSON with camelCase keys, written
atomically. Missing keys take their default; invalid values are clamped by `Settings::sanitized`.
A file that is not valid JSON is renamed to `settings.json.broken` and the defaults are used. On
the first start without a file, the registry values of version 0.7
(`HKCU\Software\AirPodsDesktop\AirPodsDesktop`) are taken over (`crates/apd-windows/src/legacy.rs`).

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `languageLocale` | string | `""` | Locale such as `de_DE`; empty follows the Windows display language |
| `appearanceMode` | `system`, `light`, `dark` | `system` | Theme of popup and settings |
| `autoRun` | bool | `false` | Start with Windows (`HKCU\...\Run`, value `AirPodsDesktop`) |
| `automaticEarDetection` | bool | `true` | Pause and resume media with the AirPods |
| `earDetectionMode` | `bothPods`, `anyPod` | `bothPods` | Which pods count as "wearing" |
| `resumeLimitMinutes` | number | `0` | Resume only within this many minutes after the pause; `0` always |
| `popupOnLidOpen` | bool | `true` | Show the popup when the case opens |
| `rssiMin` | -100 to -50 | `-80` | Ignore advertisements of unknown addresses below this signal |
| `deviceAddress` | number | `0` | Classic Bluetooth address of the bound AirPods; `0` none |
| `knownDevices` | list of `{address, name}` | `[]` | Up to 8 AirPods for switching, most recent first |
| `trayIconBattery` | `disable`, `whenLowBattery`, `always` | `disable` | Battery in the tray icon |
| `taskbarBattery` | `disable`, `text`, `icon` | `disable` | Battery next to the taskbar clock |
| `lowBatteryWarning` | bool | `true` | Notification at 20% or less |
| `quickConnect` | bool | `false` | A tray click connects `quickConnectDevice` |
| `audioAutoConnect` | bool | `false` | Connect `quickConnectDevice` when audio starts playing |
| `quickConnectDevice` | string | `""` | Container id `{GUID}` of the device to connect |
| `lowAudioLatency` | bool | `false` | Keep a silent stream open to the AirPods |
| `autoSwitchOutput` | bool | `false` | Make the AirPods the default output while connected |
| `muteMicWhenRemoved` | bool | `false` | Mute the AirPods microphone while they are off |
| `shortcutPopup` | string | `""` | Global shortcut for the popup, e.g. `Ctrl+Alt+A`; empty none |
| `shortcutConnect` | string | `""` | Global shortcut for quick connect; empty none |
| `includePrereleases` | bool | `false` | Offer pre-releases as updates |
| `skippedVersion` | string | `""` | Version the user skipped, e.g. `0.8.1` |

Shortcuts are stored normalized as `Ctrl+Alt+Shift+Super+Key` (`apd_core::shortcut::normalize`);
they need Ctrl, Alt or Super and one key A-Z, 0-9 or F1-F24.

## Build-time variables

| Variable | Used by | Effect |
| --- | --- | --- |
| `APD_UPDATER_PUBKEY` | `src-tauri/src/update.rs` (`option_env!`) | Minisign public key; without it the app offers only "View release" |
| `TAURI_SIGNING_PRIVATE_KEY`, `TAURI_SIGNING_PRIVATE_KEY_PASSWORD` | `tauri build` | Sign the installer for the updater (`createUpdaterArtifacts`) |

Local builds need none of them.

## Repository settings (GitHub)

| Name | Kind | Set by | Content |
| --- | --- | --- | --- |
| `TAURI_SIGNING_PRIVATE_KEY` | Actions secret | `make updater-key` | Private key from `~/.tauri/airpods-desktop-rs.key` |
| `TAURI_SIGNING_PRIVATE_KEY_PASSWORD` | Actions secret | `make updater-key` | Its password, only if one was given |
| `UPDATER_PUBKEY` | Actions variable | `make updater-key` | Public key from `~/.tauri/airpods-desktop-rs.key.pub` |

The workflow fails when only one of secret and variable is set, and on tags when the key is
missing. The private key never goes into the repository.

## Application constants

| Constant | File | Value |
| --- | --- | --- |
| Identifier | `src-tauri/tauri.conf.json` | `com.soulofsorrow.airpodsdesktop` (settings and log folders) |
| Repository | `Cargo.toml` `repository` | `https://github.com/SoulofSorrow/airpods-desktop-rs` (update check, About) |
| Update interval | `src-tauri/src/update.rs` | first check after 10 s, then every 6 h |
| Updater install mode | `src-tauri/tauri.conf.json` `plugins.updater.windows.installMode` | `passive` |
| Ear detection settle time | `crates/apd-core/src/trackers.rs` `WEARING_SETTLE` | 1 s |
| Low battery threshold | `crates/apd-core/src/battery_alert.rs` | 20%, re-armed above 25% |

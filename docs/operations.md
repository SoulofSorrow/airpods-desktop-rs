# Operations

Running, diagnosing and resetting the installed app. Paths and settings are in
`docs/configuration.md`, the release process in `docs/Release.md`.

## Files on the user's machine

| Path | Content |
| --- | --- |
| Install folder chosen in the installer (current-user install under `%LOCALAPPDATA%`) | Program, `NOTICE.md`, `THIRD_PARTY_LICENSES.md`, uninstaller |
| `%APPDATA%\com.soulofsorrow.airpodsdesktop\settings.json` | Settings |
| `%LOCALAPPDATA%\com.soulofsorrow.airpodsdesktop\logs\AirPodsDesktop.log` | Log, 5 MiB per file, two old files kept |
| `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`, value `AirPodsDesktop` | Autostart |

Settings > Device > "Open logs directory" opens the log folder. Log times are UTC.

## Log lines

| Line | Meaning |
| --- | --- |
| `Bound device found: <name> (<model id>)` | The bound AirPods are paired with Windows |
| `Bound device connected: true/false` | Classic Bluetooth connection changed |
| `StateManager: Side Left/Right went quiet, dropping its report.` | No advertisement from that pod for 10 s; normal while it is in the closed case |
| `StateManager: Device is lost.` | No advertisement at all for 10 s |
| `Ear detection sees: left in ear: ..., right in ear: ...` | Raw in-ear change from the advertisements |
| `Ear detection: AirPods on/off.` | Change that held for 1 s and pauses or resumes |
| `Paused media session <app>.` / `Resumed media session <app>.` | Media control through Windows |
| `Nothing to pause: no media session is playing (<apps>).` | Removed, but nothing played; lists the registered apps |
| `Not resuming playback: it was paused too long ago.` | `resumeLimitMinutes` exceeded |
| `The AirPods are the default output now.` / `Switched the default output back.` | `autoSwitchOutput` |
| `Microphone muted while the AirPods are off.` / `Microphone unmuted.` | `muteMicWhenRemoved` |
| `Version <v> is available at <url>` | Update found |
| `Update check: version <v> is available.` / `Update check: no newer release.` / `Update check failed: <error>` | Result of "Check now" in the settings |
| `Downloading version <v> from <url>` / `Download finished; starting the installer.` | Update being installed |
| `Installing version <v> failed: <error>` | Update failed; the app keeps running |
| `Popup shown (activate: ...)` / `Popup hidden.` / `Click outside the popup; hiding it.` | Popup window |

## Troubleshooting

| Symptom | Check | Remedy |
| --- | --- | --- |
| No batteries shown | `Bound device found` missing | Bind the AirPods in Settings > Device; pair them with Windows first |
| Batteries flicker or vanish | Many `went quiet` lines | Bluetooth adapter range or interference; lower the range limit (`rssiMin`, Settings > Features > "Bluetooth maximum receiving range") |
| Media does not pause | `Ear detection: AirPods off.` present? | Absent: mode `bothPods` needs both pods worn; present with `Nothing to pause`: the player is not registered with Windows media controls (browser flag "Hardware Media Key Handling") |
| Pauses and resumes by itself | `Ear detection sees` alternating faster than 1 s | Reported values held longer than 1 s; attach the log to an issue |
| Popup does not open on tray click | `Popup shown` without `Popup hidden` | Fixed in 0.8.0; otherwise restart the app and attach the log |
| Shortcut not saved | Error message in the settings | Another app owns it; choose another combination |
| "Check now" finds nothing | `Update check: no newer release.` | Expected while the newest release is a draft or not newer than the installed version |
| "Install now" missing | `installable` false: build without `UPDATER_PUBKEY` | Use an installer from a release |
| Update fails | `Installing version ... failed` | Network or proxy; the signature did not match (do not bypass); install from the release page |
| White settings window | Log around the click | Fixed in 0.8.0 (window built off the main thread) |

## Reset

1. Quit the app from the tray menu.
2. Delete `settings.json` (first start again: takes over the 0.7 registry values if present).
3. Delete the `logs` folder to start a fresh log.

## Uninstall

Windows Settings > Apps > AirPodsDesktop > Uninstall. Settings and logs stay; delete the two
`com.soulofsorrow.airpodsdesktop` folders to remove them.

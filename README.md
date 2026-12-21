<h1 align="center">
    <img src="/Assets/Icon.svg" alt="Icon" width="128">
    <br>
    AirPodsDesktop
</h1>
<p align="center">Enhance your AirPods experience on Windows</p>
<p align="center">
    <a href="https://github.com/SoulofSorrow/airpods-desktop-rs/actions/workflows/windows.yml">
        <img src="https://github.com/SoulofSorrow/airpods-desktop-rs/actions/workflows/windows.yml/badge.svg"/>
    </a>
    <a href="https://github.com/SoulofSorrow/airpods-desktop-rs/releases">
        <img src="https://img.shields.io/github/v/release/SoulofSorrow/airpods-desktop-rs?include_prereleases"/>
    </a>
    <a href="/LICENSE">
        <img src="https://img.shields.io/badge/license-GPLv3-yellow.svg"/>
    </a>
</p>
<p align="center">English | <a href="/README.de.md">Deutsch</a></p>

A rewrite of [AirPodsDesktop](https://github.com/SpriteOvO/AirPodsDesktop) by
[SpriteOvO](https://github.com/SpriteOvO) in Rust, with [Tauri](https://tauri.app) and a Vue
frontend. It keeps the original's features, animations and translations, adds new ones, and is
licensed like the original under GPL-3.0-or-later. What was taken over is listed in
[NOTICE.md](/NOTICE.md).

## Preview

| Light theme | Dark theme |
| :---: | :---: |
| <img src="/Assets/Preview-Light.gif" alt="Light theme popup animation" width="360"> | <img src="/Assets/Preview-Dark.gif" alt="Dark theme popup animation" width="360"> |

## Features

* Battery of both pods and the case in a popup and in the tray.
* The popup appears when the case is opened, without taking the focus from the app in use.
* Automatic ear detection: media pauses when a pod comes out and resumes when both are back in, or
  with a single AirPod when you prefer. Playback paused long ago can stay paused.
* A Windows notification when an AirPod or the case runs low.
* Switch between several AirPods from the tray menu.
* Keyboard shortcuts, switching audio to the AirPods when they connect, muting their microphone
  while they are off, and a battery chart with the estimated time left.
* Quick Connect: a tray click, or audio starting to play, reconnects your Bluetooth headphones.
* Battery in the taskbar, as text or as bars.
* Low audio latency: keeps the AirPods' output awake so short sounds are not cut off.
* Light, dark or system theme; 18 languages.
* Starts with Windows if you like, and installs new versions with one click.

## Supported devices

AirPods 1, AirPods 2, AirPods 3, AirPods 4, AirPods 4 (ANC), AirPods 5, AirPods Pro, AirPods Pro 2, AirPods Pro 2 (USB-C), AirPods Pro 3, AirPods Max, AirPods Max (USB-C), Powerbeats 3, BeatsX, Beats Solo3, Beats Fit Pro.

## System requirements

Windows 10 1809 or newer, or Windows 11, on x64. The installer downloads the Microsoft Edge WebView2
runtime if it is missing (Windows 11 has it built in).

Version 0.8 installs for the current user, next to an installed version 0.7. Start 0.8 once, so it
takes over the binding and the settings of 0.7, then quit 0.7 and uninstall it.

## Updates

The app looks for a new version at the start and every six hours, shows a Windows notification and
offers "Install now" in the settings (also from the tray menu). Nothing is installed without that
click. The installer is downloaded from the GitHub release and only run when its signature matches
the key built into the app. Preview releases are offered when "Preview release" is switched on in
Settings > About.

## Build and test

You need [Rust](https://rustup.rs), [Node.js 22](https://nodejs.org), the Visual Studio 2022 C++
build tools, GNU make and Git for Windows. `make` alone lists the targets.

```bash
make install   # frontend dependencies
make dev       # run with hot reload
make check     # formatting, clippy, types and all tests
make build     # installer under target/release/bundle/nsis
```

The architecture and the release process are described in [docs/](/docs/README.md).

## Contribute

* [Open an issue](https://github.com/SoulofSorrow/airpods-desktop-rs/issues/new/choose) to report bugs or
  suggest features.
* [Submit a PR](https://github.com/SoulofSorrow/airpods-desktop-rs/compare), see
  [CONTRIBUTING.md](/CONTRIBUTING.md).
* [Translate](/CONTRIBUTING.md#translations) the app into another language.

Keep `README.md` and `README.de.md` aligned.

## Third-party dependencies

Mainly [Tauri](https://github.com/tauri-apps/tauri), [Vue](https://github.com/vuejs/core),
[vue-i18n](https://github.com/intlify/vue-i18n) and [windows-rs](https://github.com/microsoft/windows-rs).
Every package in the build, with its license text, is listed in
[THIRD_PARTY_LICENSES.md](/THIRD_PARTY_LICENSES.md) (`make licenses` regenerates it).

## Credits

* [SpriteOvO/AirPodsDesktop](https://github.com/SpriteOvO/AirPodsDesktop) by SpriteOvO and its
  contributors: the original application, its animations and translations
* [OpenPods](https://github.com/adolfintel/OpenPods)
* [Discontinued Privacy: Personal Data Leaks in Apple Bluetooth-Low-Energy Continuity Protocols](https://hal.inria.fr/hal-02394619/document)
* [MagicPods](https://magicpods.app/)

## License

[GPL-3.0-or-later](/LICENSE), like the original. See [NOTICE.md](/NOTICE.md).

AirPods and Beats are trademarks of Apple Inc. This project is not affiliated with Apple.

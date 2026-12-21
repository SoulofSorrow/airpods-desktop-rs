# Notice

AirPodsDesktop (Rust) - AirPods battery, ear detection and lid popup for Windows.
Copyright (C) 2026 SoulofSorrow and contributors.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU
General Public License as published by the Free Software Foundation, either version 3 of the
License, or (at your option) any later version. It is distributed in the hope that it will be
useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
FOR A PARTICULAR PURPOSE. See [LICENSE](LICENSE) for details.

## Origin

This project is a rewrite in Rust, Tauri and Vue of
[AirPodsDesktop](https://github.com/SpriteOvO/AirPodsDesktop) by SpriteOvO,
Copyright (C) 2021-2022 SpriteOvO and the AirPodsDesktop contributors, licensed under
GPL-3.0-or-later. The rewrite is a derivative work of it and is distributed under the same license.

Taken over from the original, converted or ported:

| Part | In this repository |
| --- | --- |
| Parsing of the Bluetooth advertisements, the state handling of both AirPods, ear detection and lid detection | `crates/apd-core` (ported from C++) |
| Quick Connect, low audio latency and the battery in the taskbar | `crates/apd-core`, `crates/apd-windows` (ported from C++) |
| Animations and still images of the AirPods models | `public/animations`, `public/stills` (converted with `tools/convert-animations`) |
| Translations and the names of their translators | `src/locales` (converted with `tools/convert-translations`) |
| Application icon, tray and preview images | `Assets`, `src-tauri/icons` |
| Reading the settings and the binding of version 0.7 at the first start | `crates/apd-windows/src/legacy.rs`, `crates/apd-core/src/settings.rs` |

Contributors to the original (from its Git history): Sprite (SpriteOvO), Kashionz, SoulofSorrow,
Akhmad Qasim, z1pp090, ZHANGYANG, m-chavalinov, RyoSaebaChan, Black Angel, Austinmiller770,
chrolicious, Zippo and the translators named in the app.

The original project credits these sources, which this rewrite builds on as well:

- [OpenPods](https://github.com/adolfintel/OpenPods) (GPL-3.0)
- [Discontinued Privacy: Personal Data Leaks in Apple Bluetooth-Low-Energy Continuity Protocols](https://hal.inria.fr/hal-02394619/document)
- [MagicPods](https://magicpods.app/)

## Third-party software

The Windows build contains open source packages under MIT, Apache-2.0, BSD, ISC, Zlib, MPL-2.0,
Unicode-3.0, CDLA-Permissive-2.0 and similar licenses, all compatible with GPL-3.0. The full list
with the license texts is in [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md); the installer
places this file and `NOTICE.md` next to the program.

## Trademarks

AirPods, AirPods Pro, AirPods Max and Beats are trademarks of Apple Inc. This project is not
affiliated with, endorsed or sponsored by Apple Inc.

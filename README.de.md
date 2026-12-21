<h1 align="center">
    <img src="/Assets/Icon.svg" alt="Icon" width="128">
    <br>
    AirPodsDesktop
</h1>
<p align="center">Mehr aus deinen AirPods unter Windows herausholen</p>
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
<p align="center"><a href="/README.md">English</a> | Deutsch</p>

Eine Neuentwicklung von [AirPodsDesktop](https://github.com/SpriteOvO/AirPodsDesktop) von
[SpriteOvO](https://github.com/SpriteOvO) in Rust, mit [Tauri](https://tauri.app) und einer
Vue-Oberfläche. Sie übernimmt die Funktionen, Animationen und Übersetzungen des Originals, ergänzt
neue und steht wie das Original unter GPL-3.0-or-later. Was übernommen wurde, steht in
[NOTICE.md](/NOTICE.md).

## Vorschau

| Helles Design | Dunkles Design |
| :---: | :---: |
| <img src="/Assets/Preview-Light.gif" alt="Animation des hellen Fensters" width="360"> | <img src="/Assets/Preview-Dark.gif" alt="Animation des dunklen Fensters" width="360"> |

## Funktionen

* Akkustand beider AirPods und des Etuis im Fenster und im Infobereich.
* Das Fenster erscheint beim Öffnen des Etuis, ohne der aktiven App den Fokus zu nehmen.
* Automatische Ohrerkennung: Die Wiedergabe pausiert, wenn ein AirPod herauskommt, und läuft weiter,
  sobald beide wieder im Ohr sind, auf Wunsch auch mit nur einem AirPod. Lange pausierte Wiedergabe
  kann pausiert bleiben.
* Eine Windows-Benachrichtigung, wenn ein AirPod oder das Ladecase fast leer ist.
* Wechsel zwischen mehreren AirPods über das Menü im Infobereich.
* Tastenkürzel, Umschalten des Tons auf die AirPods beim Verbinden, stummes Mikrofon, solange sie
  nicht getragen werden, und ein Akkudiagramm mit geschätzter Restlaufzeit.
* Schnellverbindung: Ein Klick auf das Symbol im Infobereich oder der Start der Wiedergabe verbindet
  deine Bluetooth-Kopfhörer.
* Akkustand in der Taskleiste, als Text oder als Balken.
* Niedrige Audiolatenz: Hält die Audioausgabe der AirPods wach, damit kurze Töne nicht abgeschnitten
  werden.
* Helles, dunkles oder System-Design; 18 Sprachen.
* Startet auf Wunsch mit Windows und installiert neue Versionen mit einem Klick.

## Unterstützte Geräte

AirPods 1, AirPods 2, AirPods 3, AirPods 4, AirPods 4 (ANC), AirPods 5, AirPods Pro, AirPods Pro 2, AirPods Pro 2 (USB-C), AirPods Pro 3, AirPods Max, AirPods Max (USB-C), Powerbeats 3, BeatsX, Beats Solo3, Beats Fit Pro.

## Systemvoraussetzungen

Windows 10 1809 oder neuer oder Windows 11, jeweils x64. Fehlt die Microsoft-Edge-WebView2-Runtime,
lädt der Installer sie nach (Windows 11 bringt sie mit).

Version 0.8 installiert für den aktuellen Benutzer, neben einer installierten Version 0.7. Starte 0.8
einmal, damit sie Kopplung und Einstellungen von 0.7 übernimmt, beende dann 0.7 und deinstalliere sie.

## Updates

Die App sucht beim Start und alle sechs Stunden nach einer neuen Version, zeigt eine
Windows-Benachrichtigung und bietet in den Einstellungen (auch über das Menü im Infobereich)
„Jetzt installieren“ an. Ohne diesen Klick wird nichts installiert. Der Installer wird aus dem
GitHub-Release geladen und nur ausgeführt, wenn seine Signatur zum Schlüssel in der App passt.
Vorabversionen werden angeboten, wenn unter Einstellungen > Über „Vorabversion“ eingeschaltet ist.

## Bauen und testen

Du brauchst [Rust](https://rustup.rs), [Node.js 22](https://nodejs.org), die C++-Buildtools von
Visual Studio 2022, GNU make und Git for Windows. `make` allein listet die Ziele.

```bash
make install   # Frontend-Abhängigkeiten
make dev       # mit Hot Reload starten
make check     # Formatierung, Clippy, Typen und alle Tests
make build     # Installer unter target/release/bundle/nsis
```

Architektur und Release-Ablauf stehen in [docs/](/docs/README.md).

## Mitmachen

* [Issue öffnen](https://github.com/SoulofSorrow/airpods-desktop-rs/issues/new/choose), um Fehler zu
  melden oder Funktionen vorzuschlagen.
* [Pull Request stellen](https://github.com/SoulofSorrow/airpods-desktop-rs/compare), siehe
  [CONTRIBUTING.md](/CONTRIBUTING.md).
* Die App in eine weitere Sprache [übersetzen](/CONTRIBUTING.md#translations).

`README.md` und `README.de.md` inhaltlich gleich halten.

## Abhängigkeiten von Drittanbietern

Vor allem [Tauri](https://github.com/tauri-apps/tauri), [Vue](https://github.com/vuejs/core),
[vue-i18n](https://github.com/intlify/vue-i18n) und [windows-rs](https://github.com/microsoft/windows-rs).
Alle Pakete im Build mit ihren Lizenztexten stehen in
[THIRD_PARTY_LICENSES.md](/THIRD_PARTY_LICENSES.md) (`make licenses` erzeugt die Datei neu).

## Danksagungen

* [SpriteOvO/AirPodsDesktop](https://github.com/SpriteOvO/AirPodsDesktop) von SpriteOvO und den
  Mitwirkenden: die ursprüngliche Anwendung mit ihren Animationen und Übersetzungen
* [OpenPods](https://github.com/adolfintel/OpenPods)
* [Discontinued Privacy: Personal Data Leaks in Apple Bluetooth-Low-Energy Continuity Protocols](https://hal.inria.fr/hal-02394619/document)
* [MagicPods](https://magicpods.app/)

## Lizenz

[GPL-3.0-or-later](/LICENSE), wie das Original. Siehe [NOTICE.md](/NOTICE.md).

AirPods und Beats sind Marken der Apple Inc. Dieses Projekt steht in keiner Verbindung zu Apple.

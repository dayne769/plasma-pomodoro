# Pomodoro Timer for KDE Plasma 6

A native, distraction-free **Pomodoro Timer widget (Plasmoid)** for **KDE Plasma 6** featuring a crisp circular progress ring, live panel countdown, native desktop notifications, configurable audio alerts, and daily session tracking.

![Plasma 6](https://img.shields.io/badge/KDE_Plasma-6.0%2B-3daee9?logo=kde&logoColor=white)
![Qt 6 / QML](https://img.shields.io/badge/Qt6-QML-41cd52?logo=qt&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-e05246)

---

## Visual Demo

<p align="center">
  <img src="assets/demo-showcase.png" alt="Pomodoro Timer Plasmoid Showcase — Popup, Panel Widget, Tooltip, Break Modes, and KDE Notification" width="880" />
</p>

### Cycle & Countdown Preview

<p align="center">
  <img src="assets/demo-animation.gif" alt="Pomodoro Timer Animated Cycle Demo" width="380" />
</p>

---

## Features

- **Classic Pomodoro Cycle**: Focus (`25 min`), Short Break (`5 min`), and Long Break (`15 min`) every `4` sessions — all durations and cycle intervals customizable.
- **Wall-Clock Accurate**: Tracks target completion timestamps (`Date.now()`) rather than frame ticks, so system sleep, suspend, or UI throttling never causes timer drift.
- **Native Panel Widget**:
  - Circular progress ring around a custom tomato timer icon (`contents/ui/icons/pomodoro.svg`).
  - Optional tabular countdown (`MM:SS` or `MMm`) in horizontal and vertical panels (auto-compacts in narrow vertical panels).
  - **Left-click** to open/close the popup; **Middle-click** to Start/Pause directly from the panel.
  - **Right-click** contextual menu (`Start/Pause`, `Skip to Next Phase`, `Reset Current Timer`, `Reset Cycle`).
- **Interactive Popup Controls**:
  - Segmented phase switcher (`Focus`, `Short`, `Long`) and cycle progress dots.
  - Primary transport controls (`Reset`, `Start / Pause / Resume`, `Skip`) plus quick `-1 min`, `+1 min`, and `+5 min` adjustments.
  - Optional focus task note input (also shown in the panel hover tooltip).
  - Quick sound mute/unmute toggle and daily completed session counter (with automatic midnight rollover).
- **KDE Notifications & Audio Alerts**:
  - Native `org.kde.notification` desktop notifications with clickable **Start Short Break / Start Long Break / Start Focus** action buttons when auto-start is disabled.
  - Built-in KDE Ocean / Freedesktop sound presets (`Ocean Bell`, `Ocean Alarm`, `Completion Chime`, `Gentle Attention`) or any custom audio file (`.oga`, `.ogg`, `.wav`, `.mp3`, `.flac`, `.opus`) with volume control.

---

## Configuration

<p align="center">
  <img src="assets/settings-preview.png" alt="Pomodoro Timer Settings Window" width="680" />
</p>

| Setting | Default | Description |
| --- | --- | --- |
| Focus duration | `25 min` | Focus session length (`1–180 min`) |
| Short break duration | `5 min` | Short break length (`1–60 min`) |
| Long break duration | `15 min` | Long break length (`1–90 min`) |
| Long break every | `4 sessions` | Focus sessions before a long break (`1–12`) |
| Auto-start breaks / focus | `Off` | Automatically start the next phase on completion |
| KDE desktop notifications | `On` | Show completion notifications with quick-start button |
| Sound alert & volume | `Ocean Bell` / `80%` | System sound preset or custom audio file + volume |
| Panel countdown & ring | `On` (`MM:SS`) | Toggle panel text, seconds display, and progress ring |
| System theme colors | `Off` | Use Plasma theme accents instead of Pomodoro colors |

---

## Requirements

- **KDE Plasma 6.0+** (`kpackagetool6`)
- Standard Plasma 6 / Qt 6 QML modules:
  - `QtQuick`, `QtMultimedia`
  - `org.kde.plasma.plasmoid`, `org.kde.plasma.core`, `org.kde.plasma.components`, `org.kde.plasma.extras`
  - `org.kde.kirigami`, `org.kde.kcmutils`, `org.kde.notification`

---

## Installation

### Option 1: Clone and run `./install.sh` (Recommended)

```bash
git clone https://github.com/dayne769/plasma-pomodoro.git
cd plasma-pomodoro
./install.sh
```

The script automatically installs (`kpackagetool6 -t Plasma/Applet -i`) or upgrades (`-u`) the widget for your current user.

### Option 2: Manual `kpackagetool6` install

```bash
kpackagetool6 -t Plasma/Applet -i /path/to/plasma-pomodoro
```

To upgrade later from inside the repo:

```bash
git pull
kpackagetool6 -t Plasma/Applet -u .
```

To uninstall:

```bash
./uninstall.sh
# or: kpackagetool6 -t Plasma/Applet -r com.pomodoro.timer
```

---

## Adding the Widget to KDE Plasma

1. Right-click your KDE Plasma **Panel** or **Desktop** and select **Add or Manage Widgets…**
2. Search for **Pomodoro Timer**.
3. Drag it onto your panel or desktop (or click it to add).

To preview standalone in a window:

```bash
plasmawindowed com.pomodoro.timer
```

---

## Project Structure

```text
plasma-pomodoro/
├── assets/
│   ├── demo-animation.gif
│   ├── demo-showcase.png
│   └── settings-preview.png
├── contents/
│   ├── config/
│   │   ├── config.qml
│   │   └── main.xml
│   └── ui/
│       ├── icons/pomodoro.svg
│       ├── CircularProgressRing.qml
│       ├── CompactRepresentation.qml
│       ├── FullRepresentation.qml
│       ├── configGeneral.qml
│       ├── main.qml
│       └── pomodoro.js
├── install.sh
├── uninstall.sh
├── LICENSE
├── metadata.json
└── README.md
```

---
Author: 
Dayne Faulks

## License

MIT License — see [LICENSE](LICENSE).

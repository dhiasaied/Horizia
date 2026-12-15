# Horizia

> Clock, alarm, stopwatch and timer in one elegant Flutter application.

## Overview

Horizia is a time management application built with Flutter. It gathers four everyday tools, a clock, alarms, a stopwatch and timers, behind a clean tabbed interface with light, dark and system themes.

## Project Objectives

- Bring the essential time tools together in one application.
- Offer a clock that users can personalise.
- Support focus routines with several timers at once.
- Keep the interface legible, animated and consistent.

## Features

### Clock

- Analogue and digital displays
- Selectable colour themes, hand styles and fonts
- Full-screen mode

### Alarm

- Create, edit and delete alarms
- Labels, weekday repetition, sound and vibration preferences
- Individual activation

### Stopwatch

- Start, pause and reset
- Lap recording

### Timer

- Several timers running at the same time
- Named presets such as Pomodoro Focus and Quick Break
- Overview of active timers

### Appearance

- Light, dark and system themes with a saved preference

## Technologies Used

| Technology | Usage |
|---|---|
| Flutter | Cross-platform UI framework (Material Design) |
| Dart `^3.6.1` | Programming language |
| provider | Theme state management |
| shared_preferences | Saved theme preference |
| flutter_local_notifications and timezone | Alarm notification service |
| google_fonts | Interface typography |
| flutter_animate | Interface animations |

`sqflite`, `audioplayers`, `vibration`, `path_provider`, `permission_handler` and `intl` are also declared in `pubspec.yaml` but are not imported by the current code.

## UI/UX Design

Horizia follows Material Design with a palette of blue `#3B82F6`, emerald `#10B981` and amber `#F59E0B` on slate tones. Inter is used across the interface, and the bundled Digital-7 font gives the digital clock its retro character. Animated transitions accompany state changes.

## Project Architecture

Models describe alarms, stopwatch laps and timers; screens manage the state of each tool; a provider controls the theme; and `AlarmService` encapsulates notifications. The alarm screen currently manages its own in-memory list and is not yet connected to `AlarmService`, so alarms created in the interface do not trigger notifications.

## Installation

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart `^3.6.1`
- Android Studio, Xcode or Chrome, depending on the target platform
- Git

### Setup

```bash
git clone https://github.com/dhiasaied/Horizia.git
cd Horizia/Horizia
flutter pub get
```

## Getting Started

List the available devices, then launch the app:

```bash
flutter devices
flutter run
```

Run it in the browser:

```bash
flutter run -d chrome
```

Create release builds:

```bash
flutter build apk --release   # Android
flutter build web --release   # Web
```

Check the code with the static analyzer:

```bash
flutter analyze
```

## Project Structure

```text
Horizia/
├── assets/                             # Digital font, sounds and application icon
├── lib/models/                         # Alarm, stopwatch and timer models
├── lib/providers/                      # Theme provider
├── lib/screens/                        # Home and tool screens
├── lib/services/                       # Alarm notification service
├── lib/widgets/                        # Alarm dialog and tile
├── ASSETS_SETUP.md                     # Asset setup notes
├── setup_assets.bat, setup_assets.ps1  # Windows asset setup scripts
└── test/                               # Automated tests
```

## Configuration

No API key or environment variable is required. Fonts, images and sounds are declared in `pubspec.yaml`; [ASSETS_SETUP.md](ASSETS_SETUP.md) explains how they are prepared. Notifications require the permission of the user on the target platform.

## Screenshots & Preview

Screenshots have not been added to this repository yet. To preview the project, run it locally as described in [Getting Started](#getting-started).

## Video Presentation

No video presentation is currently available for this project.

## Performance & Optimization

- The clock refreshes once per second and the stopwatch every 50 milliseconds.
- Timers and animation controllers are released when their screens are disposed.
- Lists are built lazily with `ListView.builder`.

## Responsive Design

Safe areas, media queries and a layout builder adapt the tools to different screens. Layout overflow corrections are documented in [OVERFLOW_FIX_README.md](OVERFLOW_FIX_README.md).

## Security

Horizia has no account, no remote service and no data collection. Only the theme preference is stored on the device.

## Future Improvements

- Connect the alarm screen to the notification service.
- Save alarms, timers and laps between sessions.
- Play the bundled sounds when alarms and timers end.
- Add snooze and home screen widgets.

## Author

**Dhia Eddine Saied** - Full Stack Developer and UI/UX Designer

- GitHub: [@dhiasaied](https://github.com/dhiasaied)
- LinkedIn: [saied-dhia](https://www.linkedin.com/in/saied-dhia/)
- TikTok: [@devdhia](https://www.tiktok.com/@devdhia)

## License

© Dhia Eddine Saied — All Rights Reserved.

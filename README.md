# Daily Planner (خططي)

An offline-first Android app, built with Flutter, that brings daily planning, habits, challenges and gym tracking together in one place. Available in Arabic (RTL), English and German.

**[Try the live demo](https://alduhi0.github.io/daily_planner/)** in your browser. It opens with sample data, and your changes stay in your own browser.

## Features

- **Schedule:** plan tasks, appointments and work shifts by day, with reminders
- **Habits:** choose weekdays, set reminders, track streaks and completion rates, archive and restore
- **Challenges:** multi-day challenges with daily tasks
- **Gym log:** record exercises, sessions, sets, reps and weight, and export the log
- **Plan drafts:** sketch a plan with goals and mark each result
- **Stats:** charts, plus reports you can share or print as PDF
- **Backup:** export all data to a JSON file and restore it
- **Appearance:** light and dark mode, six color themes

Reminders work on Android only. All data is stored on the device. There is no account and no server.

## Tech stack

| Area | Tools |
| --- | --- |
| UI | Flutter, Material 3 |
| State management | `provider` (`ChangeNotifier`) |
| Storage | SQLite (`sqflite`), `shared_preferences` |
| Notifications | `flutter_local_notifications`, `timezone` |
| Charts and PDF | `fl_chart`, `pdf`, `printing` |
| Localization | Flutter `gen_l10n` (ARB files) |

## Run it

You need the Flutter SDK with Dart 3.12.2 or newer, the Android SDK, and an Android device or emulator.

```bash
flutter pub get
flutter run
```

Run the web demo locally:

```bash
flutter run -d chrome
```

Build an APK:

```bash
flutter build apk --release --split-per-abi
```

Release builds are currently signed with the debug key, so set up your own signing before publishing to a store.

## Project structure

```
lib/
  db/          SQLite schema and migrations
  models/      Data classes
  providers/   App state and database access
  screens/     Full pages
  services/    Notifications, backup, export, PDF reports
  widgets/     Bottom sheets and reusable widgets
  l10n/        Translations (ar, en, de)
  theme/       Color themes
web/           Web demo page and SQLite WebAssembly files
test/          Widget tests
```

Architecture notes and rules for changing the code, for people and AI assistants, are in [AGENTS.md](AGENTS.md).

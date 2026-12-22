# Guide for AI assistants and contributors

Daily Planner is an offline-first Flutter app. Android is the main platform; the web build is a public demo. Read this before changing code.

## Commands

```bash
flutter pub get
flutter analyze     # existing infos/warnings are known; add no new ones
flutter test
flutter run
flutter gen-l10n    # after editing any .arb file
```

## Architecture

Data flows one way: screen or widget → provider → SQLite, then `notifyListeners()` rebuilds the UI.

- `lib/main.dart` creates the providers, loads them, and configures theme and locale.
- `lib/screens/root_screen.dart` holds the five tabs: Schedule, Habits, Challenges, Gym, Stats.
- `lib/providers/` holds state in memory and is where feature data is read and written. Screens do not query the database.
- `lib/db/database_helper.dart` is a singleton that owns the schema and migrations.
- `lib/models/` are plain classes with `toMap` / `fromMap`.
- `lib/services/notification_service.dart` is the only place that talks to the notification plugin.
- `lib/services/backup_service.dart` exports and restores every table as JSON.

## Conventions

- IDs are UUID v4 strings. Dates are stored as `yyyy-MM-dd` text and times as `HH:mm` text. Booleans are stored as 0/1.
- Tables have no foreign keys, so delete child rows explicitly.
- Settings live in `shared_preferences`, through `SettingsProvider`.
- Arabic is the default language and is RTL. Check layouts in both directions.

## Rules when changing things

**Database schema.** Users have real data on their devices. In `database_helper.dart`:
1. Increase `version`.
2. Update the create code for new installs.
3. Add an `if (oldVersion < N)` step in `_onUpgrade`. Never edit an earlier step.
4. Beware: `_onUpgrade` reuses the `_create...Tables` helpers. If you add a column inside a helper, an upgrade that runs both the helper and your `ALTER TABLE` will fail with a duplicate column.
5. Add any new table to `_backupTables` in `backup_service.dart`, or it will be missing from backups.

**Text.** Add UI strings to all three files, `app_ar.arb` (the template), `app_en.arb` and `app_de.arb`, then run `flutter gen-l10n`. Do not edit `lib/l10n/gen/` by hand; it is generated but committed.

**Notifications.** The receivers in `AndroidManifest.xml` are required for scheduled reminders. Do not remove them.

**Secrets.** Never commit keystores, `key.properties`, `.env` files or user backups.

**Web demo.** Every push to `main` runs the tests and publishes the web build to GitHub Pages (`.github/workflows/deploy-web.yml`).
- New code must also work in the browser. `dart:io` files, `path_provider` and `permission_handler` do not; guard them with `kIsWeb`.
- Share text files through `shareTextFile` in `lib/services/text_file_sharer.dart`.
- Notifications are off on the web (`NotificationService.isSupported`).
- `lib/db/demo_data.dart` seeds sample data on the web only. Never seed on devices.
- `web/sqlite3.wasm` and `web/sqflite_sw.js` are generated. After upgrading `sqflite_common_ffi_web`, run `dart run sqflite_common_ffi_web:setup --force`.
- On Git Bash for Windows, prefix `flutter build web --base-href /daily_planner/` with `MSYS_NO_PATHCONV=1`.

**Direction.** `Icons.chevron_left` and `chevron_right` mirror themselves in RTL. Use `chevron_left` for previous and `chevron_right` for next in every language.

## Known gaps

- Some notification texts, and the exported reports, are hardcoded in Arabic.
- Release builds are signed with the debug key.
- Tests cover only app launch and navigation.
- `flutter analyze` reports deprecated `Radio` APIs and unnecessary `!` operators.

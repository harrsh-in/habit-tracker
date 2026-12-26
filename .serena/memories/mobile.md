# Technical decisions of the app

- Riverpod for state, go_router for routing, Drift for the database, fl_chart for charts.
- Internet is known by Android's own check in our Kotlin code, not by `connectivity_plus`, which misses a Wi-Fi with no internet behind it (user choice).
- Moments (`created_at`, `updated_at`, `deleted_at`, `changed_at`) are stored as UTC, in milliseconds since 1970, so they stay the same after sync. Dates and times of day (`date`, `start_date`, `scheduled_time`) are stored as plain local values with no time zone, never as UTC.
- Rows have a UUIDv4, `updated_at`, `deleted_at` as a tombstone, and `synced_at`. A row waits to be sent while `synced_at` differs from `updated_at`. A reset keeps the row as a tombstone.
- The database file is encrypted (SQLite3MultipleCiphers). The random key is in the Android Keystore.
- Version 1 has no home screen widget (user decision, so the release does not wait for it). All of it is on the branch `feat/home-widget`. To bring it back: merge `master` into that branch, then revert there the commit that removed the widget from `master`.
- The `home_widget` package stays only to run Dart for a new time zone with the app closed, which plans the reminders again.
- No own copy of `home_widget` (user choice). Flutter's Kotlin Gradle Plugin warning for it is a false alarm: Flutter searches the text of the build file, and the plugin does not apply it with built-in Kotlin on.
- Android backup and transfer to a new phone are off, as the key never leaves the phone. Without an account, history is lost on a new phone or after a reinstall.
- Schema version 1 is one fresh schema with its indexes and foreign keys. Nothing is public on Google Play yet. No version was public before 2.1.0, and the data of the testers may be lost (user choice), so the schema can still change until the first public release. After it, each change is a new version with a migration. An older development build needs its app data cleared.
- Logic for streak, score and counts starts from `HabitLog`, with no database or widgets in it.
- 100% line coverage of `mobile/lib`, checked by `scripts/check.sh`. Code that never runs in a test is marked with `coverage:ignore`.
- `integration_test/` runs on a connected phone only, never on a simulator or emulator on this computer (user rule). `app_test.dart` adds a habit to its database on every run.

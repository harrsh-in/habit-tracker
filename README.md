# Nudge - Habit Tracker

Your daily routine planner for Android. One app for habits, recurring tasks and single tasks. It works fully offline, and habits, tasks and notes stay encrypted on the phone. Usage and crash data is sent only if the user allows it.

## Features

- Repeat rules: every day, days of the week, dates of the month or year, or some days per period.
- Yes/no items, or numbers with a target and a unit.
- Streaks, scores, a calendar and statistics for each habit.
- Reminders, alarms over the lock screen, and a daily overview.
- A home screen widget with the list of today.
- Own categories with icons and colors. Dark and light theme.
- No ads and no ad tracking. Usage and crash data is off until allowed ([privacy policy](docs/privacy-policy.md)).

## Folders

- `mobile/`: the Flutter app (`com.harrsh.nudge`). Riverpod, go_router, Drift.
- `api/`: Fastify, PostgreSQL, Drizzle, better-auth. The base for sync and accounts later. The app does not use it yet.
- `docs/`: [visual design](docs/visual-design.md), [release steps](docs/release.md) and [privacy policy](docs/privacy-policy.md).
- `scripts/`: the commands below.

## Setup

- App: Flutter with Dart 3.14.3 or newer, the Android SDK and Java 17. Then `cd mobile && flutter pub get`.
- API: Node 26 or newer and pnpm. Then `cd api && pnpm install`. Docker and the Infisical CLI are needed for the local database and the secrets.

## Commands

- `bash scripts/dev.sh`: run the app on a connected phone as a release build. Add `--hot` for a debug build with hot reload.
- `bash scripts/check.sh`: fix, format and test the app and the API.
- `bash scripts/seed.sh`: fill the connected phone with test data. **It first deletes all data of the app on that phone, settings included, without asking.**
- `bash scripts/manage.sh`: menu for the local Postgres, migrations and reset of the API. Asks before it deletes anything.

## License

[AGPL-3.0](LICENSE)

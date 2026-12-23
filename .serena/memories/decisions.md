# Technical and project decisions

## Project

- Phase 1 is offline only: `mobile/` alone, with no login and no sync. `api/` is built further when a feature needs it.
- The app will be published on Google Play. Android only.
- Commits go on `master` directly, with no branch, and never include temporary files.
- One README, at the root.
- Docs and memories hold only the current state, with no history.
- No CI/CD yet.

## Names

- Application id `com.harrsh.habittracker`. Dart package `habit_tracker`, so the Android namespace is `com.harrsh.habit_tracker`.
- Docker, folders, packages and the ESLint plugin use lowercase words joined by hyphens. Docker volumes and networks get an explicit `name:`.
- Ids are `actionId`, `entryId` and so on, never `id`.
- The data class of the `actions` table is `ActionItem`, as Flutter has an `Action` class.
- `ActionKind` is stored by name. `api/src/contracts/action.ts` uses the same names.

## Mobile

- Riverpod for state, go_router for routing, Drift for the database, fl_chart for charts.
- Rows are ready for sync: UUIDv4, `updated_at`, and `deleted_at` as a tombstone. A reset keeps the row as a tombstone.
- The database file is encrypted (SQLite3MultipleCiphers). The random key is in the Android Keystore.
- Android backup and transfer to a new phone are off, as the key never leaves the phone. History is lost on a new phone or after a reinstall until sync exists.
- Schema version 1 is one fresh schema with its indexes and foreign keys. It is fixed once the app is released, and each later change is a new version with a migration. An older development build needs its app data cleared.
- Logic for streak, score and counts starts from `HabitLog`, with no database or widgets in it.
- 100% line coverage of `mobile/lib`, checked by `scripts/check.sh`. Code that never runs in a test is marked with `coverage:ignore`.
- `integration_test/` runs on a connected phone only, and adds a habit to its database on every run.

## API

- better-auth with email and password.
- Migrations are in `api/drizzle/`, found from the working directory, so run API commands inside `api/`.
- Secrets come from Infisical, path `/`. The only environment is `prod`.
- Sync, when it is built: `POST /sync/push` with changes in batches, `GET /sync/pull?since=<timestamp>`. The last write wins by `updated_at`.

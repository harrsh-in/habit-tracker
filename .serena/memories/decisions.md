# Decisions

- Name: Habit Tracker. Android application id `com.harrsh.habittracker`. Dart package `habit_tracker`, so the Android namespace stays `com.harrsh.habit_tracker`.
- Two top-level folders, `api/` and `mobile/`. Not a monorepo. Shared TypeScript packages were folded into `api/src` (`contracts/`, `db/`) and `api/eslint/`.
- Phase 1 is offline only: `mobile/` alone, local SQLite, no backend, no auth, no sync. Build `api/` only when a feature needs it (sync, accounts). Keep the `Action` model sync-ready (UUIDv4, `updated_at`, `deleted_at`).
- Mobile stack: Riverpod (state), go_router (routing), Drift (local SQLite database). Why: web search (2026 blogs, no formal survey) names these the common choices; Drift is preferred over sqflite for offline-first because queries can be streams. Code lives in `mobile/lib/core/`. The `actions` table is in `database.dart` (data class `ActionItem`, to avoid Flutter's `Action`). After changing a table, run `dart run build_runner build` in `mobile`.
- Theme: follows device by default, user can pick dark, light or system in Settings (not saved after restart yet). Calm look, accent used on about 2% of screen (selected tab, checkmarks, active pill). Accent: `#C71C56` in both themes (user choice, teal did not stand out in light mode), on-accent `#FFFFFF`. Surfaces and text are pure: light is white with black text, dark is black with white text (user choice). Avoid alarming red for overdue: use muted amber for needs-attention (light mode needs darker amber than `#D97706`, it fails contrast on white) and quiet grey for skipped.
- Colors: all app colors live in `mobile/lib/core/app_colors.dart`. Widgets use `context.colors.<name>`, never inline hex or alpha. Exception to pure surfaces: the bottom sheet is white in light and `#0F0F0F` in dark (user choice), the bottom bar stays pure. Add button on Today is a flat (no shadow) solid highlight circle with a white plus. It opens a bottom sheet with Habit, Recurring task and Task.
- Auth: better-auth with email and password. Planned for when the backend is added.
- Database: Drizzle on PostgreSQL. Migrations folder is `api/drizzle/`, found from the working directory, so run API commands inside `api/`.
- ESLint naming rules live in `api/eslint/` under the plugin name `habit-tracker`.
- Strict Prettier and ESLint for the API. Flutter uses `flutter_lints` plus extra rules, and `dart format`.
- Infisical for env. The only environment is `prod` (secrets at path `/`), so it is the default everywhere. Add other environments only when the user says so.
- Docker compose for local Postgres, run only through `scripts/manage.sh`. No CI/CD yet.
- Naming: Docker, folders, files, packages and ESLint plugin use lowercase words joined by hyphens (`habit-tracker-local-postgres`). Volumes and networks get explicit `name:` so compose adds no underscores. Underscores only where the tool needs them: Dart package `habit_tracker`, Android namespace, Postgres variables.

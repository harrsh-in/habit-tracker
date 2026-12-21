# Decisions

- Name: Habit Tracker. Android application id `com.harrsh.habittracker`. Dart package `habit_tracker`, so the Android namespace stays `com.harrsh.habit_tracker`.
- Two top-level folders, `api/` and `mobile/`. Not a monorepo. Shared TypeScript packages were folded into `api/src` (`contracts/`, `db/`) and `api/eslint/`.
- Phase 1 is offline only: `mobile/` alone, local SQLite, no backend, no auth, no sync. Build `api/` only when a feature needs it (sync, accounts). Keep the `Action` model sync-ready (UUIDv4, `updated_at`, `deleted_at`).
- Android renders with Skia, not Impeller (`EnableImpeller=false` in `AndroidManifest.xml`). Why: Impeller Vulkan fails shader compile on the Adreno test device (A069P). Revisit when Flutter fixes it.
- Auth: better-auth with email and password. Planned for when the backend is added.
- Database: Drizzle on PostgreSQL. Migrations folder is `api/drizzle/`, found from the working directory, so run API commands inside `api/`.
- ESLint naming rules live in `api/eslint/` under the plugin name `habit-tracker`.
- Strict Prettier and ESLint for the API. Flutter uses `flutter_lints` plus extra rules, and `dart format`.
- Infisical for env. The only environment is `prod` (secrets at path `/`), so it is the default everywhere. Add other environments only when the user says so.
- Docker compose for local Postgres, run only through `scripts/manage.sh`. No CI/CD yet.
- Naming: Docker, folders, files, packages and ESLint plugin use lowercase words joined by hyphens (`habit-tracker-local-postgres`). Volumes and networks get explicit `name:` so compose adds no underscores. Underscores only where the tool needs them: Dart package `habit_tracker`, Android namespace, Postgres variables.

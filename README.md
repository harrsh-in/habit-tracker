# Habit Tracker

Your daily routine planner. One app for habits, recurring tasks and one-off tasks. Offline first, synced to the cloud.

- `api`: Fastify, PostgreSQL, Drizzle, better-auth. One pnpm package.
- `mobile`: Flutter Android app (`com.harrsh.habittracker`).

## Commands

- `bash scripts/dev.sh`: run the Flutter app as a release build. Add `--hot` for a debug build with hot reload. Does not start the API.
- `bash scripts/seed.sh`: remove all data of the app on the connected phone, settings included, then add test habits, tasks and recurring tasks with their activity. It does not ask first. The data is in `mobile/tool/seed.dart`.
- `bash scripts/manage.sh`: menu for Docker (local Postgres), migrations, Drizzle Studio and reset. All Docker commands are in this file. Asks before anything destructive.
- `bash scripts/check.sh`: fix, format and verify the API and the app.
- First run: `cd api && pnpm install`.
- Secrets come from Infisical (`.infisical.yaml` at the root, root path `/`).

# habit-tracker

Two folders: `api/` and `mobile/`. Each has its own tooling.

- Product rules: `mem:product`
- Look and behaviour of the app: `mem:ui`
- Reminders, alarms and overview: `mem:notifications`
- Technical and project decisions: `mem:decisions`
- Current screens and components: `docs/visual-design.md`
- Release steps: `docs/release.md`

## Folders

- `mobile/`: Flutter Android app, offline first. The only part in use in phase 1.
- `api/`: Fastify, PostgreSQL, Drizzle, better-auth. For sync and accounts later.

## Scripts

- `scripts/dev.sh`: runs the app as a release build, as debug builds lag. `--hot` gives a debug build with hot reload.
- `scripts/check.sh`: the full gate for the API and the app.
- `scripts/seed.sh`: clears all data of the app on the connected phone, settings included, and adds test data (`mobile/tool/seed.dart`). It installs a temporary seed build, because only the app can read the database key.
- `scripts/manage.sh`: menu for Docker, migrations and reset of the API. All Docker commands are there.

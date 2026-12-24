# Nudge

Two folders: `api/` and `mobile/`. Each has its own tooling.

- Product rules: `mem:product`
- Look and behaviour of the app: `mem:ui`
- Reminders, alarms and overview: `mem:notifications`
- Technical and project decisions: `mem:decisions`
- Current screens and components: `docs/visual-design.md`
- Release steps: `docs/release.md` for the app, `docs/api-release.md` for the server

## Folders

- `mobile/`: Flutter Android app, offline first. The only part users have so far.
- `api/`: Fastify, PostgreSQL, Redis, Drizzle, better-auth. Has accounts. Sync comes later. Only the account pages of the app call it.

## Scripts

- `scripts/dev.sh`: runs the app as a release build, as debug builds lag. `--hot` gives a debug build with hot reload.
- `scripts/check.sh`: the full gate for the API and the app.
- `scripts/seed.sh`: clears all data of the app on the connected phone, settings included, and adds test data (`mobile/tool/seed.dart`). It installs a temporary seed build, because only the app can read the database key.
- `scripts/local-api.sh`: not a command. `dev.sh` and `seed.sh` load it, so their app uses the API on this computer.
- `scripts/manage.sh`: menu for Docker, migrations and reset of the API. All Docker commands are there.

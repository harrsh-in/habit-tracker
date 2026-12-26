# Nudge

Three folders: `api/`, `mobile/` and `web/`.

- Product rules: `mem:product`
- Look and behaviour of the app: `mem:ui`
- Reminders, alarms and overview: `mem:notifications`
- Project, releases, git and names: `mem:decisions`
- Technical decisions of the app (database, packages, widget, tests): `mem:mobile`
- PostHog, consent, privacy policy: `mem:usage_data`
- Web pages, hosting, deploy, backups, API setup, secrets: `mem:server`
- Sign-up, login, passwords, sessions, logout, blocking, Play Integrity: `mem:accounts`
- Sync between phone and server, both sides: `mem:sync`
- Current screens and components: `docs/visual-design.md`
- Release steps: `docs/release.md` for the app, `docs/api-release.md` for the server. Daily work on the server: `docs/server.md`

## Folders

- `mobile/`: Flutter Android app, offline first. The only part users have so far.
- `api/`: Fastify, PostgreSQL, Redis, Drizzle, better-auth. Has accounts and sync. The app calls it only on the account pages, and in `mobile/lib/core/sync/` for a logged-in user.
- `web/`: the pages of `https://nudge.harrsh.com`, plain HTML and CSS.

## Scripts

- `scripts/dev.sh`: runs the app as a release build, as debug builds lag. `--hot` gives a debug build with hot reload.
- `scripts/check.sh`: the full gate for the API and the app.
- `scripts/seed.sh`: clears all data of the app on the connected phone, settings included, and adds test data (`mobile/tool/seed.dart`). It installs a temporary seed build, because only the app can read the database key.
- `scripts/e2e.sh`: tests login and sync on the connected phone against the API and databases on this computer (`mobile/integration_test/sync_test.dart`). It removes the app and its data from the phone, and puts the normal build back.
- `scripts/local-api.sh`: not a command. `dev.sh`, `seed.sh` and `e2e.sh` load it, so their app uses the API on this computer.
- `scripts/manage.sh`: menu for Docker, migrations and reset of the API, and the deploy to the server. All Docker commands are there.

# habit-tracker

Two folders, not a monorepo: `api/` and `mobile/`. No Turbo, no pnpm workspace.

- Product: `mem:product`
- Decisions: `mem:decisions`

## Folders

- `api/`: Fastify, PostgreSQL, Drizzle, better-auth. One package with all tooling config. Not used in phase 1 (offline only, see `mem:decisions`).
- `mobile/`: Flutter Android, offline first (Drift, UUIDv4).
- `scripts/dev.sh` runs only the app, as a release build by default, because debug builds lag. `--hot` gives a debug build with hot reload. `scripts/check.sh` is the full gate.
- `scripts/seed.sh` clears all data of the app on the connected phone, settings included, and adds test data (`mobile/tool/seed.dart`; user choice), through a temporary seed build, because only the app can read the database key.
- `scripts/manage.sh` is the menu for Docker, migrations and reset. Docker commands live only there.

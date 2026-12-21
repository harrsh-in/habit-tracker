# habit-tracker

Two folders, not a monorepo: `api/` and `mobile/`. No Turbo, no pnpm workspace.

- Product: `mem:product`
- Decisions: `mem:decisions`

## Folders

- `api/`: Fastify, PostgreSQL, Drizzle, better-auth. One package with all tooling config. Not used in phase 1 (offline only, see `mem:decisions`).
- `mobile/`: Flutter Android, offline first (`sqflite`, UUIDv4).
- `scripts/dev.sh` starts both. `scripts/check.sh` is the full gate.
- `scripts/manage.sh` is the menu for Docker, migrations and reset. Docker commands live only there.

---
name: fastify-api
description: Use ONLY when editing, creating, or reviewing Fastify API code in api/ (routes, plugins, hooks, services). Do NOT trigger for mobile/ (Flutter) tasks.
paths:
  - 'api/**'
metadata:
  source: https://github.com/TheCodePace/fastify-skills (trimmed for this repo)
---

# Fastify API

Scope: `api/` only. Never apply to `mobile/`.

## Project facts

- Fastify 5, ESM, TypeScript. Build with tsup, dev with tsx.
- `buildApp()` in `src/app.ts`. Every plugin is registered by hand. No autoload.
- Env is parsed in `src/config.ts` with zod.
- One package. No monorepo. Docker, ESLint, Prettier and Drizzle config are in `api/`.
- Validation: zod schemas in `src/contracts/`. No Fastify route `schema:` and no type provider.
- Database: drizzle (`src/db/`), PostgreSQL. Migrations by drizzle-kit into `api/drizzle/`.
- Auth: better-auth in `src/modules/auth/`, email and password, 6-digit codes by email, bearer token. Served under `/api/auth/*`.
- Turnstile: every path without a session needs a token (`publicPaths` in `src/modules/auth/auth.ts`). `GET /turnstile` serves the page the app opens to get it. Tests replace Cloudflare with a fake `fetch`.
- Redis: codes, the rate limits of Better Auth and a copy of the sessions. The other rate limits are counted in memory.
- Logger: one pino instance from `src/lib/logger.ts`, passed into `buildApp`.
- Sync in `src/modules/sync/`: `POST /sync/push` and `GET /sync/pull?after=<change>&before=<day>`, at most 500 rows each. A pull page holds the newest days first, up to the rest of its last day, plus every changed category and action. Last write wins by `updated_at`. `change` is the number of the push, counted per user.
- Errors: throw `AppError` (`src/lib/errors.ts`). Every error is `{code, message}`, the shape of Better Auth.
- Signed-in routes: call `requireUser` (`src/modules/auth/require-user.ts`) in the plugin, then read `request.userId`.
- Layout: `modules/<domain>/*.routes.ts` and `*.service.ts`, plus `plugins/` and `lib/`.
- Tests: vitest, files next to the code (`*.test.ts`). SQL runs on PGlite, a Postgres inside the test process (`src/modules/sync/sync.routes.test.ts`).
- Not built: response envelope, database plugin. Add them when a task needs them.

## Rules

Read a rule file only when the task touches it. Files are in `rules/`.

| File | Read when |
| --- | --- |
| `route-best-practices.md` | adding or changing routes |
| `clean-architecture.md` | deciding where code goes (route, service, lib) |
| `encapsulation.md` | writing plugins, using `fastify-plugin`, scoping guards |
| `decorators.md` | decorating instance/request/reply, typing with `declare module` |
| `hooks-lifecycle.md` | adding hooks (`onRequest`, `onSend`, `onReady`, `onClose`) |
| `error-handling.md` | throwing errors, changing error handler |
| `content-type-parser.md` | custom body parsers, body limits |
| `cors-security.md` | CORS, origin/host checks, security headers |
| `logging.md` | logging, redaction |
| `configuration.md` | env, server options, startup, shutdown, health |
| `performance.md` | slow handlers, streaming, limits, queries |
| `testing.md` | writing tests |

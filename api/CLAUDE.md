# API

For any work in this folder, use the `fastify-api` skill (`.claude/skills/fastify-api/SKILL.md`). Ignore `mobile/`. It is the Flutter app.

This is one package. Docker, ESLint, Prettier, TypeScript and Drizzle config all live here.

## Always enforced

These rules apply to every task in this folder, including plan mode, planning, review and editing.

- Before any plan or edit, invoke the `fastify-api` skill and read the matching file in `.claude/skills/fastify-api/rules/`.
- Use the `karpathy-guidelines` skill for every code change. Make the smallest change that fixes the problem. Add no extra features.
- If a planned change breaks a rule, stop and tell the user. Do not continue silently.
- Close a Better Auth path that the app does not use (`unusedPaths` in `src/modules/auth/auth.ts`). A test reads all paths and fails on a new one.
- A Better Auth path that takes a password needs a limit in `customRules` (`src/modules/auth/auth.ts`), unless Better Auth has one for it. The default lets 100 guesses through in 10 seconds.
- Check every text from a client with `textUpTo` or `isLongerThan` (`src/contracts/limits.ts`), and every date with `src/contracts/dates.ts`. Never count all characters of a text: 4 MB of it takes 400 MB of memory. One value that Postgres cannot store makes the whole push fail.
- Never log values that a user typed. A Postgres error has them in `detail` (`src/lib/logger.ts`).
- After a change, run `pnpm run check-types` and `pnpm run lint` in `api`. Report failures as they are.

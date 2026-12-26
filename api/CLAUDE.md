# API

Ignore `mobile/`. It is the Flutter app.

## Always enforced

These rules apply to every task in this folder, including plan mode, planning, review and editing.

- Before any plan or edit, invoke the `fastify-api` skill and read the matching file in `.claude/skills/fastify-api/rules/`.
- If a planned change breaks a rule, stop and tell the user. Do not continue silently.
- Close a Better Auth path that the app does not use (`unusedPaths` in `src/modules/auth/auth.ts`). A test reads all paths and fails on a new one.
- A Better Auth path that takes a password needs a limit in `customRules` (`src/modules/auth/auth.ts`), unless Better Auth has one for it. The default lets 100 guesses through in 10 seconds.
- Check every text from a client with `textUpTo` or `isLongerThan` (`src/contracts/limits.ts`), and every date with `src/contracts/dates.ts`. Never count all characters of a text: 4 MB of it takes 400 MB of memory. One value that Postgres cannot store makes the whole push fail.
- Never log values that a user typed. A Postgres error has them in `detail` (`src/lib/logger.ts`).
- Every call to an outside service needs a time limit, the request for its access token too. A client library can have none (`src/lib/google-api.ts`).
- After a change, run `pnpm run check-types` and `pnpm run lint` in `api`.

## Never build these by hand

| Need | Use |
| --- | --- |
| Row times, amounts, owner column, no-store | `syncMoments`, `amountSchema`, `targetSchema`, `ownerId`, `noStore` |
| One field of a body, rate limit, rows in a batch, Better Auth database | `bodyField`, `perMinute`, `limitPerUser`, `countRows`, `postgresAdapter` |
| The auth with the real services, refuse a blocked user | `createServerAuth`, `refuseBlocked` |
| Call a Google API as a service account | `createGoogleFetch` |
| Is a user Pro, save what Google says about a purchase | `requirePro`, `hasAccess`, `savePurchase` |
| Save and acknowledge a purchase, find an account by its id | `keepPurchase`, `findAccount` |
| Stop what still renews for a user | `stopRenewals` |
| Compare two app versions | `isOlderVersion` |
| Delete an account and its logins on the server, find its id by the email | `eraseAccount`, `findUserId` |
| A verified account with Pro, for a script | `createProAccount` |
| Tests: rows, database, signed-up user, email code, rate limit hits | `test/rows.ts`, `createTestDatabase`, `createLogIn`, `readCode`, `countLimited` |
| Tests: Google Play and Pub/Sub, a service account, the row of a user | `createFakeGoogle`, `testCredentials`, `insertUser` |
| Tests: a logger that stays quiet | `testLogger` |

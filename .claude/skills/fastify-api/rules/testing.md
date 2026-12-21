---
title: Testing
---

# Testing

Runner: vitest (`pnpm run test` in `apps/api`). Tests sit next to the code as `*.test.ts`. `src/test/build-test-app.ts` builds the app with fake connections.

## Integration: `inject()`

Build the app with `buildApp` and call routes without a network port.

```ts
const app = buildApp({ env, connections, logger });
await app.ready();
const res = await app.inject({ method: 'GET', url: '/health' });
expect(res.statusCode).toBe(200);
await app.close();
```

- Create a fresh app per test file. Always `await app.close()`.
- Pass fake `connections` (in-memory or test database). Never use production services.
- Send body with `payload`, headers with `headers`. Parse with `res.json()`.
- Test status code, body shape (success envelope, `AppError` code), and auth failures.

## Unit

- Test service functions and helpers (`parseBody`, slug rules) without Fastify.
- Pass dependencies in as arguments. This is why services take `database` as input.
- Cover: valid input, invalid input, edge values, error code thrown.

## Rules

- Do not mock Fastify itself. Use `inject()`.
- Do not share state between tests. Reset the database or use a transaction per test.
- Keep tests next to code or in one `test/` folder. Match what the repo picks first.

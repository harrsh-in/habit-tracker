---
title: CORS and Security
---

# CORS and security

No CORS plugin is used: the only client is the Flutter app, not a browser. It sends no `Origin`, so auth for it is by token. Better Auth checks the `Origin` of browsers for `/api/auth/*`.

## Rules

- The Turnstile page is the only HTML. It sets its own `content-security-policy` and `x-content-type-options`. Keep them.
- Auth responses use no-store.
- Rate limiting: use `@fastify/rate-limit` in the plugin of the routes, counted per user (`src/modules/sync/sync.routes.ts`). `/api/auth` has the limits of Better Auth.
- Trust `request.ip` only when `trustProxy` is set correctly.
- Never put secrets in query strings.

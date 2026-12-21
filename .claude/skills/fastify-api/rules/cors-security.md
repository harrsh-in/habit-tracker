---
title: CORS and Security
---

# CORS and security

Origin, host and header checks are hand-written hooks. CORS uses `@fastify/cors`. The Flutter app sends no browser `Origin`, so auth for it is by token, not by origin.

## CORS

- Use an explicit allow-list (`origin: env.CORS_ORIGINS`). Never `origin: true` or `'*'` with credentials.
- List methods you really use.
- Allow-list comes from env, not hard-coded.

## Rules

- Keep `onRequest` host and origin checks. Unsafe methods (POST, PUT, PATCH, DELETE) need an allowed `Origin`.
- Security headers in `onSend`: `x-content-type-options`, `content-security-policy`, `referrer-policy`. Keep them.
- Auth responses use no-store.
- Rate limiting: use `@fastify/rate-limit` when a task needs it.
- Trust `request.ip` only when `trustProxy` is set correctly.
- Never put secrets in query strings.

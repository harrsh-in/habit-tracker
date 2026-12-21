---
title: Decorators and TypeScript types
---

# Decorators

Use `decorate`, `decorateRequest`, `decorateReply`. Never assign extra properties with `as any`.

```ts
fastify.decorate('database', database);
fastify.decorateRequest('session', null);

fastify.addHook('preHandler', async (request) => {
  request.session = await loadSession(request);
});
```

## Types

Declare every decorator in a `declare module 'fastify'` block.

```ts
declare module 'fastify' {
  interface FastifyInstance {
    database: Database;
  }
  interface FastifyRequest {
    session: Session | null;
  }
}
```

## Rules

- Declare request/reply decorators before use. Set the initial value to `null` for objects. Never put a shared object as the initial value (it is shared across requests).
- For per-request values on Fastify 5, use `decorateRequest('x', null)` and set in a hook. Getters need `{ getter() {} }`.
- Instance decorators are scoped like plugins. Share them with `fastify-plugin`.
- Check `hasDecorator` / `hasRequestDecorator` when a plugin may load twice.
- Keep types in one place per plugin. Do not repeat the same augmentation in two files.
- Prefer `unknown` plus narrowing to `any`. Use `FastifyRequest`, `FastifyReply`, `FastifyInstance` types from `fastify`.

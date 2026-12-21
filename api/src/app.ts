import type { FastifyInstance } from 'fastify';

import Fastify from 'fastify';

export function buildApp(): FastifyInstance {
  const app = Fastify({ logger: true });

  app.get('/live', () => ({ status: 'ok' }));

  return app;
}

import type { Auth } from './modules/auth/auth';
import type { FastifyBaseLogger, FastifyInstance } from 'fastify';

import { randomUUID } from 'node:crypto';

import Fastify from 'fastify';

import { authRoutes } from './modules/auth/auth.routes';
import { turnstileRoutes } from './modules/turnstile/turnstile.routes';

interface AppDependencies {
  auth: Auth;
  turnstileSiteKey: string;
  logger: FastifyBaseLogger;
}

export function buildApp({
  auth,
  turnstileSiteKey,
  logger,
}: AppDependencies): FastifyInstance {
  const app = Fastify({
    loggerInstance: logger,
    genReqId: () => randomUUID(),
    requestTimeout: 30_000,
    // The wait for Redis at the start has its own limit, REDIS_STARTUP_RETRY_WINDOW_MS.
    pluginTimeout: 0,
    forceCloseConnections: 'idle',
  });

  app.get('/live', () => ({ status: 'ok' }));
  app.register(authRoutes, { auth });
  app.register(turnstileRoutes, { siteKey: turnstileSiteKey });

  return app;
}

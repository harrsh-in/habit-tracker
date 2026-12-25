import type { Database } from './db';
import type { Auth } from './modules/auth/auth';
import type { FastifyBaseLogger, FastifyInstance } from 'fastify';

import { randomUUID } from 'node:crypto';

import Fastify from 'fastify';

import { handleError } from './lib/errors';
import { authRoutes } from './modules/auth/auth.routes';
import { syncRoutes } from './modules/sync/sync.routes';
import { turnstileRoutes } from './modules/turnstile/turnstile.routes';

interface AppDependencies {
  auth: Auth;
  database: Database;
  turnstileSiteKey: string;
  logger: FastifyBaseLogger;
}

export function buildApp({
  auth,
  database,
  turnstileSiteKey,
  logger,
}: AppDependencies): FastifyInstance {
  const app = Fastify({
    loggerInstance: logger,
    genReqId: () => randomUUID(),
    requestTimeout: 30_000,
    // The wait for Redis at the start has its own limit, REDIS_STARTUP_RETRY_WINDOW_MS.
    pluginTimeout: 0,
    // The proxy (proxy/Caddyfile) reaches the API from a private address of Docker. It passes on the address of the client, which counts for the rate limits.
    trustProxy: 'uniquelocal',
    forceCloseConnections: 'idle',
  });

  app.setErrorHandler(handleError);
  app.get('/live', () => ({ status: 'ok' }));
  app.register(authRoutes, { auth });
  app.register(turnstileRoutes, { siteKey: turnstileSiteKey });
  app.register(syncRoutes, { prefix: '/sync', auth, database });

  return app;
}

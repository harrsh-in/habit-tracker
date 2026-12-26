import type { VersionGate } from './contracts/version-gate';
import type { Database } from './db';
import type { Auth } from './modules/auth/auth';
import type { PlayApi } from './modules/purchases/play-api';
import type { FastifyBaseLogger, FastifyInstance } from 'fastify';

import { randomUUID } from 'node:crypto';

import Fastify from 'fastify';

import { handleError } from './lib/errors';
import { authRoutes } from './modules/auth/auth.routes';
import { healthRoutes, okStatus } from './modules/health/health.routes';
import { purchaseRoutes } from './modules/purchases/purchases.routes';
import { syncRoutes } from './modules/sync/sync.routes';
import { turnstileRoutes } from './modules/turnstile/turnstile.routes';
import { requireCurrentApp } from './modules/version-gate/require-current-app';
import { versionGateRoutes } from './modules/version-gate/version-gate.routes';

interface AppDependencies {
  auth: Auth;
  database: Database;
  play: PlayApi | undefined;
  pingRedis: () => Promise<unknown>;
  turnstileSiteKey: string;
  versionGate: VersionGate;
  logger: FastifyBaseLogger;
}

export function buildApp({
  auth,
  database,
  play,
  pingRedis,
  turnstileSiteKey,
  versionGate,
  logger,
}: AppDependencies): FastifyInstance {
  const app = Fastify({
    loggerInstance: logger,
    genReqId: () => randomUUID(),
    // The proxy (nginx/nudge.conf) reaches the API from a private address of Docker. It passes on the address of the client, which counts for the rate limits.
    trustProxy: 'uniquelocal',
    requestTimeout: 30_000,
    // The wait for Redis at the start has its own limit, REDIS_STARTUP_RETRY_WINDOW_MS.
    pluginTimeout: 0,
    forceCloseConnections: 'idle',
  });

  app.setErrorHandler(handleError);
  app.addHook('onRequest', requireCurrentApp(versionGate));
  app.get('/live', () => okStatus);
  app.register(healthRoutes, { database, pingRedis });
  app.register(versionGateRoutes, { versionGate });
  app.register(authRoutes, { auth });
  app.register(turnstileRoutes, { siteKey: turnstileSiteKey });
  app.register(syncRoutes, { prefix: '/sync', auth, database, play });
  app.register(purchaseRoutes, {
    prefix: '/purchases',
    auth,
    database,
    play,
  });

  return app;
}

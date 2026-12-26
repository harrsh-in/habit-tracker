import type { VersionGate } from '../contracts/version-gate';
import type { Database } from '../db';
import type { Email } from '../lib/email';
import type { Auth } from '../modules/auth/auth';
import type { CheckIntegrity } from '../modules/integrity/integrity-check';
import type { PlayApi } from '../modules/purchases/play-api';
import type { FastifyInstance } from 'fastify';

import { memoryAdapter } from 'better-auth/adapters/memory';
import { drizzle } from 'drizzle-orm/pglite';

import { buildApp } from '../app';
import { createLogger } from '../lib/logger';
import { createAuth } from '../modules/auth/auth';
import { createMemoryStorage } from '../modules/auth/memory-storage';

export const testAuthEnv = {
  BETTER_AUTH_SECRET: 'a-secret-that-is-only-used-in-tests',
  BETTER_AUTH_URL: 'http://localhost:8000',
  TURNSTILE_SECRET_KEY: 'turnstile-secret',
};

interface TestApp {
  app: FastifyInstance;
  auth: Auth;
  emails: Email[];
  // Every row that Better Auth keeps in Postgres, by table.
  authTables: Record<string, unknown[]>;
}

// The default database has no connection, so only a test that reaches it has to make one. Play Integrity passes unless a test says otherwise. Without [play] no purchase can be checked. Better Auth keeps its rows in memory, unless a test gives [authDatabase].
export function buildTestApp(
  database: Database = drizzle.mock(),
  checkIntegrity: CheckIntegrity = async () => Promise.resolve(true),
  play?: PlayApi,
  authDatabase?: Parameters<typeof createAuth>[0]['database'],
  versionGate: VersionGate = {
    minAndroidVersion: '0.0.0',
    isForceUpdateEnabled: false,
  },
): TestApp {
  const logger = createLogger({ LOG_LEVEL: 'fatal', NODE_ENV: 'test' });
  const emails: Email[] = [];
  const authTables = { user: [], session: [], account: [] };
  const auth = createAuth({
    env: testAuthEnv,
    database: authDatabase ?? memoryAdapter(authTables),
    secondaryStorage: createMemoryStorage(),
    sendEmail: async (email) => {
      emails.push(email);
      return Promise.resolve();
    },
    checkIntegrity,
    billing: { database, play },
    logger,
  });

  return {
    app: buildApp({
      auth,
      database,
      play,
      pingRedis: async () => Promise.resolve(),
      turnstileSiteKey: 'turnstile-site-key',
      versionGate,
      logger,
    }),
    auth,
    emails,
    authTables,
  };
}

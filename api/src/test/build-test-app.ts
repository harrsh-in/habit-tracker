import type { Email } from '../lib/email';
import type { FastifyInstance } from 'fastify';

import { memoryAdapter } from 'better-auth/adapters/memory';

import { buildApp } from '../app';
import { createLogger } from '../lib/logger';
import { createAuth } from '../modules/auth/auth';

// Same behaviour as Redis for the calls Better Auth makes. Nothing expires, because no test runs that long.
function createMemoryStorage() {
  const stored = new Map<string, string>();

  return {
    get: (key: string) => stored.get(key) ?? null,
    set: (key: string, content: string) => void stored.set(key, content),
    delete: (key: string) => void stored.delete(key),
    getAndDelete: (key: string) => {
      const content = stored.get(key) ?? null;
      stored.delete(key);
      return content;
    },
    increment: (key: string) => {
      const count = Number(stored.get(key) ?? 0) + 1;
      stored.set(key, String(count));
      return count;
    },
  };
}

export function buildTestApp(): { app: FastifyInstance; emails: Email[] } {
  const logger = createLogger({ LOG_LEVEL: 'fatal', NODE_ENV: 'test' });
  const emails: Email[] = [];
  const auth = createAuth({
    env: {
      BETTER_AUTH_SECRET: 'a-secret-that-is-only-used-in-tests',
      BETTER_AUTH_URL: 'http://localhost:8000',
      TURNSTILE_SECRET_KEY: 'turnstile-secret',
    },
    database: memoryAdapter({ user: [], session: [], account: [] }),
    secondaryStorage: createMemoryStorage(),
    sendEmail: async (email) => {
      emails.push(email);
      return Promise.resolve();
    },
    logger,
  });

  return {
    app: buildApp({ auth, turnstileSiteKey: 'turnstile-site-key', logger }),
    emails,
  };
}

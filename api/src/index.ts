import { redisStorage } from '@better-auth/redis-storage';
import { drizzleAdapter } from 'better-auth/adapters/drizzle';

import { buildApp } from './app';
import { parseEnv } from './config';
import { createDatabase, isSchemaCurrent } from './db';
import { createEmailSender } from './lib/email';
import { createLogger } from './lib/logger';
import { connectRedis, createRedis } from './lib/redis';
import { createAuth } from './modules/auth/auth';

const shutdownTimeoutMs = 10_000;

const env = parseEnv(process.env);
const logger = createLogger(env);
const { database, pool } = createDatabase(env, logger);
const redis = createRedis(env.REDIS_URL, logger);
const auth = createAuth({
  env,
  database: drizzleAdapter(database, {
    provider: 'pg',
    usePlural: true,
    transaction: true,
  }),
  secondaryStorage: redisStorage({ client: redis, keyPrefix: 'nudge:auth:' }),
  sendEmail: createEmailSender(env),
  logger: logger.child({ module: 'auth' }),
});
const app = buildApp({
  auth,
  database,
  pingRedis: async () => redis.ping(),
  turnstileSiteKey: env.TURNSTILE_SITE_KEY,
  logger,
});

app.addHook('onReady', async () => {
  await connectRedis(redis, env.REDIS_STARTUP_RETRY_WINDOW_MS);
  if (!(await isSchemaCurrent(pool))) {
    throw new Error(
      'The database has pending migrations. Apply them, then start the API again.',
    );
  }
});
app.addHook('onClose', async () => {
  redis.disconnect();
  await pool.end();
});

async function shutDown(): Promise<void> {
  // A stuck connection must not keep the process alive.
  setTimeout(() => process.exit(1), shutdownTimeoutMs).unref();
  await app.close();
}

process.once('SIGINT', () => void shutDown());
process.once('SIGTERM', () => void shutDown());

try {
  await app.listen({ port: env.PORT, host: env.HOST });
} catch (error) {
  logger.fatal({ error }, 'The API did not start');
  process.exitCode = 1;
  await shutDown();
}

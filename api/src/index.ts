import { buildApp } from './app';
import { parseEnv } from './config';
import { createDatabase, isSchemaCurrent } from './db';
import { createLogger } from './lib/logger';
import { connectRedis, createRedis } from './lib/redis';
import { createServerAuth } from './modules/auth/create-server-auth';
import { deleteUnpaid } from './modules/purchases/delete-unpaid';
import {
  createNotificationReader,
  startNotifications,
} from './modules/purchases/notifications';
import { createPlayApi } from './modules/purchases/play-api';

const shutdownTimeoutMs = 10_000;

const env = parseEnv(process.env);
const logger = createLogger(env);
const { database, pool } = createDatabase(env, logger);
const redis = createRedis(env.REDIS_URL, logger);
const billingAccount = env.PLAY_BILLING_SERVICE_ACCOUNT;
const subscription = env.PLAY_NOTIFICATIONS_SUBSCRIPTION;
const play = billingAccount && createPlayApi(billingAccount);
const auth = createServerAuth({ env, database, redis, play, logger });
let stopNotifications: (() => Promise<void>) | undefined;
const app = buildApp({
  auth,
  database,
  play,
  pingRedis: async () => redis.ping(),
  turnstileSiteKey: env.TURNSTILE_SITE_KEY,
  versionGate: {
    minAndroidVersion: env.MIN_ANDROID_VERSION,
    isForceUpdateEnabled: env.IS_FORCE_UPDATE_ENABLED,
  },
  logger,
});

app.addHook('onReady', async () => {
  await connectRedis(redis, env.REDIS_STARTUP_RETRY_WINDOW_MS);
  if (!(await isSchemaCurrent(pool))) {
    throw new Error(
      'The database has pending migrations. Apply them, then start the API again.',
    );
  }
  if (billingAccount && play && subscription !== undefined) {
    const notificationLogger = logger.child({ module: 'notifications' });
    stopNotifications = startNotifications(
      createNotificationReader({
        database,
        play,
        credentials: billingAccount,
        subscription,
        logger: notificationLogger,
      }),
      async (read) =>
        deleteUnpaid({ auth, database, logger: notificationLogger }, read),
      notificationLogger,
    );
  }
});
app.addHook('onClose', async () => {
  await stopNotifications?.();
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

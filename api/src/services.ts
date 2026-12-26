import type { ApiEnv } from './config';

import { createDatabase } from './db';
import { createLogger } from './lib/logger';
import { createRedis } from './lib/redis';
import { createServerAuth } from './modules/auth/create-server-auth';
import { createPlayApi } from './modules/purchases/play-api';

// What the server and scripts/manage-user.ts both run on. Redis is not connected yet.
export function createServices(env: ApiEnv) {
  const logger = createLogger(env);
  const { database, pool } = createDatabase(env, logger);
  const redis = createRedis(env.REDIS_URL, logger);
  const billingAccount = env.PLAY_BILLING_SERVICE_ACCOUNT;
  const play = billingAccount && createPlayApi(billingAccount);
  const auth = createServerAuth({ env, database, redis, play, logger });
  return { logger, database, pool, redis, play, auth };
}

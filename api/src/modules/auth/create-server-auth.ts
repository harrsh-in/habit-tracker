import type { ApiEnv } from '../../config';
import type { Database } from '../../db';
import type { Redis } from 'ioredis';
import type { Logger } from 'pino';

import { redisStorage } from '@better-auth/redis-storage';

import { createEmailSender } from '../../lib/email';
import { createAuth } from './auth';
import { postgresAdapter } from './postgres-adapter';

interface ServerAuthDependencies {
  env: ApiEnv;
  database: Database;
  redis: Redis;
  logger: Logger;
}

// The auth of the server, with its real services.
export const createServerAuth = ({
  env,
  database,
  redis,
  logger,
}: ServerAuthDependencies) =>
  createAuth({
    env,
    database: postgresAdapter(database),
    secondaryStorage: redisStorage({ client: redis, keyPrefix: 'nudge:auth:' }),
    sendEmail: createEmailSender(env),
    logger: logger.child({ module: 'auth' }),
  });

import type { ApiEnv } from '../../config';
import type { Database } from '../../db';
import type { PlayApi } from '../purchases/play-api';
import type { Redis } from 'ioredis';
import type { Logger } from 'pino';

import { redisStorage } from '@better-auth/redis-storage';

import { createEmailSender } from '../../lib/email';
import { createGoogleDecoder } from '../integrity/google-decoder';
import { createIntegrityCheck } from '../integrity/integrity-check';
import { createAuth } from './auth';
import { postgresAdapter } from './postgres-adapter';

interface ServerAuthDependencies {
  env: ApiEnv;
  database: Database;
  redis: Redis;
  // Undefined without `PLAY_BILLING_SERVICE_ACCOUNT`.
  play: PlayApi | undefined;
  logger: Logger;
}

// The auth of the server, with its real services.
export const createServerAuth = ({
  env,
  database,
  redis,
  play,
  logger,
}: ServerAuthDependencies) => {
  const account = env.PLAY_INTEGRITY_SERVICE_ACCOUNT;
  const authLogger = logger.child({ module: 'auth' });

  return createAuth({
    env,
    database: postgresAdapter(database),
    secondaryStorage: redisStorage({ client: redis, keyPrefix: 'nudge:auth:' }),
    sendEmail: createEmailSender(env),
    checkIntegrity: createIntegrityCheck({
      mode: env.PLAY_INTEGRITY_MODE,
      decodeToken: account && createGoogleDecoder(account),
      logger: authLogger,
    }),
    billing: { database, play },
    logger: authLogger,
  });
};

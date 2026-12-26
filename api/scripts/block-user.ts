import { z } from 'zod';

import { parseEnv } from '../src/config';
import { createDatabase } from '../src/db';
import { createLogger } from '../src/lib/logger';
import { connectRedis, createRedis } from '../src/lib/redis';
import { createServerAuth } from '../src/modules/auth/create-server-auth';
import { setBlocked } from '../src/modules/auth/set-blocked';

// Run by scripts/manage.sh: `block <email>` or `unblock <email>`.
const [command, email] = z
  .tuple([z.enum(['block', 'unblock']), z.email().toLowerCase()])
  .parse(process.argv.slice(2));

const env = parseEnv(process.env);
const logger = createLogger(env);
const { database, pool } = createDatabase(env, logger);
const redis = createRedis(env.REDIS_URL, logger);

try {
  await connectRedis(redis, env.REDIS_STARTUP_RETRY_WINDOW_MS);
  const auth = createServerAuth({ env, database, redis, logger });
  if (!(await setBlocked(auth, email, command === 'block'))) {
    throw new Error('No account has this email.');
  }
  logger.info(`Done: ${command}`);
} finally {
  redis.disconnect();
  await pool.end();
}

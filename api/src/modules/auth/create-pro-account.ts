import type { ApiEnv } from '../../config';
import type { Database } from '../../db';
import type { FastifyBaseLogger } from 'fastify';

import { eq } from 'drizzle-orm';

import { users } from '../../db/schemas';
import { createAuth } from './auth';
import { createMemoryStorage } from './memory-storage';
import { postgresAdapter } from './postgres-adapter';

interface AccountDependencies {
  env: Pick<
    ApiEnv,
    'BETTER_AUTH_SECRET' | 'BETTER_AUTH_URL' | 'TURNSTILE_SECRET_KEY'
  >;
  database: Database;
  logger: FastifyBaseLogger;
}

// Makes an account with Pro for a script. Its email counts as verified, so no email is sent and no code is needed.
export async function createProAccount(
  { env, database, logger }: AccountDependencies,
  account: { name: string; email: string; password: string },
): Promise<void> {
  const auth = createAuth({
    env,
    database: postgresAdapter(database),
    // Nobody logs in here, so nothing has to be kept.
    secondaryStorage: createMemoryStorage(),
    sendEmail: async () => Promise.resolve(),
    // Server calls are not checked.
    checkIntegrity: async () => Promise.resolve(true),
    // It deletes no account.
    billing: { database, play: undefined },
    logger,
  });
  await auth.api.signUpEmail({ body: account });
  await database
    .update(users)
    .set({ emailVerified: true, proGrantedAt: new Date() })
    .where(eq(users.email, account.email));
}

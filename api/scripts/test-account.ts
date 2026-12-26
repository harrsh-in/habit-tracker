import { eq } from 'drizzle-orm';
import { z } from 'zod';

import { parseEnv } from '../src/config';
import { createDatabase } from '../src/db';
import { users } from '../src/db/schemas';
import { createLogger } from '../src/lib/logger';
import { createAuth } from '../src/modules/auth/auth';
import { postgresAdapter } from '../src/modules/auth/postgres-adapter';
import { createMemoryStorage } from '../src/test/memory-storage';

// Makes or deletes the account of scripts/e2e.sh. Its email counts as verified, so no code is sent.
const env = parseEnv(process.env);
if (new URL(env.DATABASE_URL).hostname !== '127.0.0.1') {
  throw new Error('Test accounts are only for the database on this computer.');
}
const command = z.enum(['create', 'delete']).parse(process.argv[2]);
const { E2E_EMAIL: email, E2E_PASSWORD: password } = z
  .object({
    E2E_EMAIL: z.email().endsWith('@example.com'),
    E2E_PASSWORD: z.string(),
  })
  .parse(process.env);

const logger = createLogger(env);
const { database, pool } = createDatabase(env, logger);

try {
  if (command === 'create') {
    const auth = createAuth({
      env,
      database: postgresAdapter(database),
      // Nobody logs in here, so nothing has to be kept.
      secondaryStorage: createMemoryStorage(),
      sendEmail: async () => Promise.resolve(),
      // Server calls are not checked.
      checkIntegrity: async () => Promise.resolve(true),
      logger,
    });
    await auth.api.signUpEmail({ body: { name: 'Test', email, password } });
    await database
      .update(users)
      // With Pro, or the server refuses the sync of the test.
      .set({ emailVerified: true, proGrantedAt: new Date() })
      .where(eq(users.email, email));
  } else {
    await database.delete(users).where(eq(users.email, email));
  }
} finally {
  await pool.end();
}

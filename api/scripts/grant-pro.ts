import { text } from 'node:stream/consumers';

import { eq } from 'drizzle-orm';
import { z } from 'zod';

import { parseEnv } from '../src/config';
import { createDatabase } from '../src/db';
import { users } from '../src/db/schemas';
import { createLogger } from '../src/lib/logger';
import { createProAccount } from '../src/modules/auth/create-pro-account';

// Run by scripts/manage.sh: `grant <email>`, `remove <email>`, or `reviewer <email>` with the password of the new account as input.
const [command, email] = z
  .tuple([z.enum(['grant', 'remove', 'reviewer']), z.email().toLowerCase()])
  .parse(process.argv.slice(2));

const env = parseEnv(process.env);
const logger = createLogger(env);
const { database, pool } = createDatabase(env, logger);

try {
  if (command === 'reviewer') {
    const password = await text(process.stdin);
    await createProAccount(
      { env, database, logger },
      { name: 'Reviewer', email, password },
    );
  } else {
    const changed = await database
      .update(users)
      .set({ proGrantedAt: command === 'grant' ? new Date() : null })
      .where(eq(users.email, email))
      .returning({ id: users.id });
    if (changed.length === 0) throw new Error('No account has this email.');
  }
  logger.info(`Done: ${command}`);
} finally {
  await pool.end();
}

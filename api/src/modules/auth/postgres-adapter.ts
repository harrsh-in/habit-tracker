import type { Database } from '../../db';

import { drizzleAdapter } from 'better-auth/adapters/drizzle';

// Where Better Auth keeps its rows.
export const postgresAdapter = (database: Database) =>
  drizzleAdapter(database, {
    provider: 'pg',
    usePlural: true,
    transaction: true,
  });

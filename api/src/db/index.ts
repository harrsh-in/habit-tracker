import type { NodePgDatabase } from 'drizzle-orm/node-postgres';

import { drizzle } from 'drizzle-orm/node-postgres';
import { Pool } from 'pg';

import * as schemas from './schemas';

export type * from './schemas';
export { isSchemaCurrent, runMigrations } from './migrations';
export type { NodePgDatabase };
export type DrizzleSchema = typeof schemas;
export type Database = NodePgDatabase<DrizzleSchema>;

export interface DatabaseClient {
  database: Database;
  pool: Pool;
}

export function createDatabase(databaseUrl: string): DatabaseClient {
  const pool = new Pool({
    connectionString: databaseUrl,
    max: 10,
    connectionTimeoutMillis: 5_000,
    // UTC keeps session-local date functions stable; the timeouts stop one slow query from holding locks and a connection.
    options: '-c timezone=UTC -c statement_timeout=30000',
  });
  const database = drizzle({
    client: pool,
    schema: schemas,
    casing: 'snake_case',
  });
  return { database, pool };
}

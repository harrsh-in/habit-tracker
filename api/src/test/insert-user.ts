import type { Database } from '../db';

import { randomUUID } from 'node:crypto';

import { users } from '../db/schemas';

// Adds the row of a user and gives the id. A test sets the columns it is about.
export async function insertUser(
  database: Database,
  columns: Partial<typeof users.$inferInsert> = {},
): Promise<string> {
  const id = columns.id ?? randomUUID();
  await database
    .insert(users)
    .values({ name: 'Asha', email: `${id}@example.com`, ...columns, id });
  return id;
}

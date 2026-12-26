import type { Database } from '../../db';
import type { Auth } from '../auth/auth';
import type { ReadNotifications } from './notifications';
import type { FastifyBaseLogger } from 'fastify';

import { and, eq, isNull, lt, notExists } from 'drizzle-orm';

import { purchases, users } from '../../db/schemas';

// An account is only for Pro, and has this long to pay (user choice).
const payWithinMs = 48 * 60 * 60 * 1000;

interface CleanupDependencies {
  auth: Auth;
  database: Database;
  logger: FastifyBaseLogger;
}

// Deletes the accounts that did not pay in time. A waiting notification can hold a payment, so all are read first, and a failed read deletes nothing.
export async function deleteUnpaid(
  { auth, database, logger }: CleanupDependencies,
  read: ReadNotifications,
): Promise<void> {
  let count;
  do count = await read();
  while (count > 0);

  const unpaid = await database
    .select({ id: users.id })
    .from(users)
    .where(
      and(
        lt(users.createdAt, new Date(Date.now() - payWithinMs)),
        isNull(users.proGrantedAt),
        isNull(users.blockedAt),
        notExists(
          database
            .select()
            .from(purchases)
            .where(eq(purchases.userId, users.id)),
        ),
      ),
    );
  if (unpaid.length === 0) return;

  // As the delete-user path of Better Auth does, so the sessions in Redis go too.
  const { internalAdapter } = await auth.$context;
  for (const { id } of unpaid) {
    await internalAdapter.deleteUser(id);
    await internalAdapter.deleteUserSessions(id);
  }
  logger.info({ count: unpaid.length }, 'Deleted accounts that did not pay');
}

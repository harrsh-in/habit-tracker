import { randomUUID } from 'node:crypto';

import { eq } from 'drizzle-orm';
import { migrate } from 'drizzle-orm/pglite/migrator';
import { afterAll, beforeAll, describe, expect, it, vi } from 'vitest';

import { purchases, users } from '../../db/schemas';
import { createLogger } from '../../lib/logger';
import { buildTestApp, testAuthEnv } from '../../test/build-test-app';
import { createFakeGoogle, subscription } from '../../test/fake-google';
import { insertUser } from '../../test/insert-user';
import { createTestDatabase } from '../../test/test-database';
import { createProAccount } from '../auth/create-pro-account';
import { postgresAdapter } from '../auth/postgres-adapter';
import { deleteUnpaid } from './delete-unpaid';
import { createNotificationReader } from './notifications';
import { createPlayApi } from './play-api';
import { findAccount } from './purchases.service';

vi.mock(
  'google-auth-library',
  async () => (await import('../../test/fake-google')).googleAuthLibrary,
);

const hoursAgo = (hours: number) => new Date(Date.now() - hours * 3_600_000);

describe('deleteUnpaid', () => {
  const { client, database } = createTestDatabase();
  const logger = createLogger({ LOG_LEVEL: 'fatal', NODE_ENV: 'test' });
  const credentials = { client_email: 'a@example.com', private_key: 'k' };
  const play = createPlayApi(credentials);
  const google = createFakeGoogle();
  const read = createNotificationReader({
    database,
    play,
    credentials,
    subscription: 'projects/nudge/subscriptions/play',
    logger,
  });
  // With its rows in the database, as on the server.
  const { app, auth } = buildTestApp(
    database,
    undefined,
    play,
    postgresAdapter(database),
  );

  const cleanUp = async () => deleteUnpaid({ auth, database, logger }, read);
  const isThere = async (userId: string) =>
    (await findAccount(database, userId)) !== undefined;
  const addUnpaid = async () =>
    insertUser(database, { createdAt: hoursAgo(49) });
  // A payment that only a notification tells about.
  const notifyPayment = (accountId: string) => {
    const purchaseToken = randomUUID();
    google.purchases.set(purchaseToken, subscription('ACTIVE', { accountId }));
    google.notify({
      subscriptionNotification: { notificationType: 4, purchaseToken },
    });
  };

  beforeAll(async () => {
    await migrate(database, { migrationsFolder: 'drizzle' });
    vi.stubGlobal('fetch', google.fetch);
  });
  afterAll(async () => {
    vi.unstubAllGlobals();
    await app.close();
    await client.close();
  });

  it('deletes only an old account with no purchase, grant or block', async () => {
    const unpaid = await addUnpaid();
    const kept = await Promise.all(
      [
        { createdAt: hoursAgo(47) },
        { createdAt: hoursAgo(49), proGrantedAt: new Date() },
        { createdAt: hoursAgo(49), blockedAt: new Date() },
      ].map(async (columns) => insertUser(database, columns)),
    );
    const refunded = await addUnpaid();
    await database.insert(purchases).values({
      purchaseToken: randomUUID(),
      userId: refunded,
      plan: 'lifetime',
      status: 'revoked',
      isRenewing: false,
    });

    await cleanUp();

    expect(await isThere(unpaid)).toBe(false);
    expect(await Promise.all([...kept, refunded].map(isThere))).toEqual([
      true,
      true,
      true,
      true,
    ]);
  });

  it('ends the logins of a deleted account', async () => {
    const account = {
      name: 'Asha',
      email: 'late@example.com',
      password: 'First-password-1',
    };
    const make = async () =>
      createProAccount({ env: testAuthEnv, database, logger }, account);
    await make();
    await expect(make()).rejects.toThrow('User already exists');
    const signedIn = await auth.api.signInEmail({
      body: account,
      returnHeaders: true,
    });
    const token = String(signedIn.headers.get('set-auth-token'));
    const session = async () =>
      auth.api.getSession({
        headers: new Headers({ authorization: `Bearer ${token}` }),
      });
    expect(await session()).not.toBeNull();
    await database
      .update(users)
      .set({ proGrantedAt: null, createdAt: hoursAgo(49) })
      .where(eq(users.email, account.email));

    await cleanUp();

    expect(await session()).toBeNull();
    expect(await isThere(signedIn.response.user.id)).toBe(false);
  });

  it('reads the waiting notifications first', async () => {
    const userId = await addUnpaid();
    notifyPayment(userId);

    await cleanUp();

    expect(await isThere(userId)).toBe(true);
  });

  it.each(['pubsub', 'play'] as const)(
    'deletes nothing while %s is down',
    async (service) => {
      const userId = await addUnpaid();
      notifyPayment(randomUUID());
      google.down.add(service);

      await expect(cleanUp()).rejects.toThrow('answered 503');

      google.down.clear();
      expect(await isThere(userId)).toBe(true);
    },
  );
});

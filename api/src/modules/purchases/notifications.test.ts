import type { ReadNotifications } from './notifications';

import { randomUUID } from 'node:crypto';

import { eq } from 'drizzle-orm';
import { migrate } from 'drizzle-orm/pglite/migrator';
import { afterAll, beforeAll, describe, expect, it, vi } from 'vitest';

import { purchases } from '../../db/schemas';
import { createLogger } from '../../lib/logger';
import {
  createFakeGoogle,
  lifetime,
  subscription,
} from '../../test/fake-google';
import { insertUser } from '../../test/insert-user';
import { createTestDatabase } from '../../test/test-database';
import { createNotificationReader, startNotifications } from './notifications';
import { createPlayApi } from './play-api';

vi.mock(
  'google-auth-library',
  async () => (await import('../../test/fake-google')).googleAuthLibrary,
);
// The wait after a failure.
vi.mock('node:timers/promises', () => ({
  setTimeout: async () => Promise.resolve(),
}));

const logger = createLogger({ LOG_LEVEL: 'fatal', NODE_ENV: 'test' });
const renewed = 2;
const revoked = 12;

describe('notifications', () => {
  const { client, database } = createTestDatabase();
  const credentials = { client_email: 'a@example.com', private_key: 'k' };
  const google = createFakeGoogle();
  const read = createNotificationReader({
    database,
    play: createPlayApi(credentials),
    credentials,
    subscription: 'projects/nudge/subscriptions/play',
    logger,
  });

  const notifySubscription = (
    purchaseToken: string,
    notificationType = renewed,
  ) =>
    google.notify({
      subscriptionNotification: { notificationType, purchaseToken },
    });
  const notifyVoided = (purchaseToken: string) =>
    google.notify({
      voidedPurchaseNotification: { purchaseToken, productType: 1 },
    });
  const stored = async (purchaseToken: string) =>
    database.query.purchases.findFirst({
      where: eq(purchases.purchaseToken, purchaseToken),
    });
  const addPurchase = async () => {
    const purchaseToken = randomUUID();
    await database.insert(purchases).values({
      purchaseToken,
      userId: await insertUser(database),
      plan: 'yearly',
      status: 'active',
      paidUntil: new Date(),
      isRenewing: true,
    });
    return purchaseToken;
  };
  const isAcknowledged = (purchaseToken: string) =>
    google.acknowledged.some((path) => path.includes(purchaseToken));

  beforeAll(async () => {
    await migrate(database, { migrationsFolder: 'drizzle' });
    vi.stubGlobal('fetch', google.fetch);
  });
  afterAll(async () => {
    vi.unstubAllGlobals();
    await client.close();
  });

  it.each([
    ['a renewal', 'ACTIVE', renewed, { status: 'active', isRenewing: true }],
    ['a cancel', 'CANCELED', 3, { status: 'canceled', isRenewing: false }],
    ['a hold', 'ON_HOLD', 5, { status: 'on_hold' }],
    ['a revoke', 'ACTIVE', revoked, { status: 'revoked', isRenewing: false }],
  ])('saves %s', async (_name, state, type, expected) => {
    const purchaseToken = await addPurchase();
    google.purchases.set(purchaseToken, subscription(state));
    const ackId = notifySubscription(purchaseToken, type);

    expect(await read()).toBe(1);

    expect(await stored(purchaseToken)).toMatchObject(expected);
    expect(google.confirmed).toContain(ackId);
  });

  it('keeps a voided purchase revoked', async () => {
    const purchaseToken = await addPurchase();
    google.purchases.set(purchaseToken, subscription('ACTIVE'));
    notifyVoided(purchaseToken);
    await read();
    notifySubscription(purchaseToken);
    await read();

    expect(await stored(purchaseToken)).toMatchObject({ status: 'revoked' });
  });

  it('links an unknown token by the account id', async () => {
    const userId = await insertUser(database);
    const [monthly, forever, voided] = [
      randomUUID(),
      randomUUID(),
      randomUUID(),
    ];
    google.purchases.set(
      monthly,
      subscription('ACTIVE', { accountId: userId }),
    );
    google.purchases.set(forever, lifetime('PURCHASED', userId));
    google.purchases.set(
      voided,
      subscription('EXPIRED', { accountId: userId }),
    );
    notifySubscription(monthly);
    google.notify({
      oneTimeProductNotification: {
        notificationType: 1,
        purchaseToken: forever,
        sku: 'pro_lifetime',
      },
    });
    notifyVoided(voided);

    await read();

    expect(await stored(monthly)).toMatchObject({ userId, status: 'active' });
    expect(await stored(forever)).toMatchObject({ userId, plan: 'lifetime' });
    expect(await stored(voided)).toMatchObject({ userId, status: 'revoked' });
    expect([monthly, forever, voided].map(isAcknowledged)).toEqual([
      true,
      true,
      false,
    ]);
  });

  it.each(['', randomUUID()])(
    'leaves a purchase of no account (%s) unacknowledged',
    async (accountId) => {
      const purchaseToken = randomUUID();
      google.purchases.set(
        purchaseToken,
        subscription('ACTIVE', { accountId }),
      );
      const ackId = notifySubscription(purchaseToken);

      await read();

      expect(await stored(purchaseToken)).toBeUndefined();
      expect(isAcknowledged(purchaseToken)).toBe(false);
      expect(google.confirmed).toContain(ackId);
    },
  );

  it('stops a renewal that a blocked account turned on again', async () => {
    const accountId = await insertUser(database, { blockedAt: new Date() });
    const purchaseToken = randomUUID();
    google.purchases.set(purchaseToken, subscription('ACTIVE', { accountId }));
    notifySubscription(purchaseToken);

    await read();

    expect(google.canceled).toEqual([
      [purchaseToken, 'USER_REQUESTED_STOP_RENEWALS'],
    ]);
  });

  it('does not confirm a message that failed', async () => {
    const failed = notifySubscription(randomUUID());
    const done = google.notify({ testNotification: { version: '1.0' } });
    google.down.add('play');

    await expect(read()).rejects.toThrow('Google Play answered 503');

    google.down.clear();
    expect(google.confirmed).toContain(done);
    expect(google.confirmed).not.toContain(failed);
  });

  it('confirms what it can never use', async () => {
    const ackIds = [
      google.send('not JSON'),
      google.send(JSON.stringify({ packageName: 'com.example.other' })),
      google.notify({ testNotification: { version: '1.0' } }),
      // Google does not know the token.
      notifySubscription(randomUUID()),
    ];

    expect(await read()).toBe(ackIds.length);

    expect(google.confirmed).toEqual(expect.arrayContaining(ackIds));
  });
});

describe('startNotifications', () => {
  afterAll(() => {
    vi.useRealTimers();
  });

  it('runs the hourly task an hour after the start and after a failure', async () => {
    vi.useFakeTimers({ toFake: ['Date'] });
    // The minutes that pass during each read, and whether it fails.
    const reads = [
      [59, false],
      [2, false],
      [59, true],
      [30, false],
      [31, false],
    ] as const;
    const calls: string[] = [];
    const { promise, resolve } = Promise.withResolvers<undefined>();
    let readCount = 0;
    const read: ReadNotifications = async () => {
      const step = reads[readCount];
      if (!step) {
        resolve(undefined);
        return 0;
      }
      const [minutes, isFailing] = step;
      readCount += 1;
      calls.push(`read ${readCount}`);
      vi.setSystemTime(Date.now() + minutes * 60_000);
      if (isFailing) throw new Error('down');
      return Promise.resolve(0);
    };
    const stop = startNotifications(
      read,
      async () => {
        calls.push('hourly');
        return Promise.resolve();
      },
      logger,
    );

    await promise;
    await stop();

    expect(calls).toEqual([
      'read 1',
      'read 2',
      'hourly',
      'read 3',
      'read 4',
      'read 5',
      'hourly',
    ]);
  });

  it('stops a read that waits', async () => {
    const stop = startNotifications(
      async (signal) =>
        new Promise((_resolve, reject) => {
          signal?.addEventListener('abort', () => {
            reject(new Error('aborted'));
          });
        }),
      async () => Promise.resolve(),
      logger,
    );

    await expect(stop()).resolves.toBeUndefined();
  });
});

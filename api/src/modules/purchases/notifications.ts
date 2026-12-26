import type { ProductId } from '../../contracts/purchase';
import type { Database } from '../../db';
import type { ServiceAccount } from '../../lib/google-api';
import type { PlayApi } from './play-api';
import type { FastifyBaseLogger } from 'fastify';

import { setTimeout as wait } from 'node:timers/promises';

import { eq } from 'drizzle-orm';
import { z } from 'zod';

import {
  lifetimeProductId,
  subscriptionProductId,
} from '../../contracts/purchase';
import { purchases } from '../../db/schemas';
import { appPackage } from '../../lib/app-package';
import { createGoogleFetch } from '../../lib/google-api';
import { findAccount, keepPurchase } from './purchases.service';

// Without a message a pull waits for a time that Google does not state.
const pullTimeoutMs = 120_000;
const maxMessages = 10;
const retryMs = 60_000;
const hourMs = 60 * 60 * 1000;

const revokedType = 12;

const tokenSchema = z.object({ purchaseToken: z.string() });

// What a message is about. Null for one with no purchase, such as a test from Play Console.
const notificationSchema = z
  .object({
    packageName: z.literal(appPackage),
    subscriptionNotification: tokenSchema
      .extend({ notificationType: z.number() })
      .optional(),
    oneTimeProductNotification: tokenSchema
      .extend({ sku: z.literal(lifetimeProductId) })
      .optional(),
    voidedPurchaseNotification: tokenSchema
      // 1 is a subscription, 2 a one-time product.
      .extend({ productType: z.union([z.literal(1), z.literal(2)]) })
      .optional(),
  })
  .transform(
    ({
      subscriptionNotification: subscription,
      oneTimeProductNotification: oneTime,
      voidedPurchaseNotification: voided,
    }): {
      productId: ProductId;
      purchaseToken: string;
      isRevoked: boolean;
    } | null => {
      if (subscription) {
        return {
          productId: subscriptionProductId,
          purchaseToken: subscription.purchaseToken,
          isRevoked: subscription.notificationType === revokedType,
        };
      }
      if (oneTime) {
        return {
          productId: oneTime.sku,
          purchaseToken: oneTime.purchaseToken,
          isRevoked: false,
        };
      }
      if (voided) {
        return {
          productId:
            voided.productType === 1
              ? subscriptionProductId
              : lifetimeProductId,
          purchaseToken: voided.purchaseToken,
          isRevoked: true,
        };
      }
      return null;
    },
  );

const pullSchema = z.object({
  receivedMessages: z
    .array(
      z.object({
        ackId: z.string(),
        message: z.object({ data: z.string().default('') }),
      }),
    )
    .default([]),
});

// Reads one batch of notifications and gives the number of its messages. Throws when one of them failed.
export type ReadNotifications = (signal?: AbortSignal) => Promise<number>;

interface ReaderDependencies {
  database: Database;
  play: PlayApi;
  credentials: ServiceAccount;
  subscription: string;
  logger: FastifyBaseLogger;
}

export function createNotificationReader({
  database,
  play,
  credentials,
  subscription,
  logger,
}: ReaderDependencies): ReadNotifications {
  const googleFetch = createGoogleFetch(
    credentials,
    'https://www.googleapis.com/auth/pubsub',
    pullTimeoutMs,
  );
  const call = async (method: string, body: object, signal?: AbortSignal) => {
    const response = await googleFetch(
      `https://pubsub.googleapis.com/v1/${subscription}:${method}`,
      body,
      signal,
    );
    if (!response.ok) throw new Error(`Pub/Sub answered ${response.status}`);
    return response.json();
  };

  // A message is only a signal, so Google is asked what the purchase is now.
  const apply = async (encoded: string) => {
    let notification;
    try {
      notification = notificationSchema.parse(
        JSON.parse(Buffer.from(encoded, 'base64').toString()),
      );
    } catch {
      // It would come again for ever.
      logger.warn('A notification could not be read');
      return;
    }
    if (!notification) {
      logger.info('A notification without a purchase came');
      return;
    }

    const { productId, purchaseToken, isRevoked } = notification;
    const isThisToken = eq(purchases.purchaseToken, purchaseToken);
    const stored = await database.query.purchases.findFirst({
      columns: { userId: true },
      where: isThisToken,
    });
    const revoked = { status: 'revoked', isRenewing: false } as const;
    if (stored && isRevoked) {
      await database.update(purchases).set(revoked).where(isThisToken);
      return;
    }

    const purchase = await play.getPurchase(productId, purchaseToken);
    if (!purchase) {
      logger.warn('Google Play does not know the purchase of a notification');
      return;
    }
    const ownerId = stored?.userId ?? purchase.accountId;
    const account =
      ownerId === undefined ? undefined : await findAccount(database, ownerId);
    // Not acknowledged, so Google refunds it.
    if (!account) {
      logger.warn('No account has the purchase of a notification');
      return;
    }
    await keepPurchase(
      database,
      play,
      account.id,
      { productId, purchaseToken },
      isRevoked ? { ...purchase, ...revoked } : purchase,
    );
    // A blocked user turned the renewal on again in Google Play, which only an unblock allows (user choice).
    if (account.blockedAt && !isRevoked && purchase.isRenewing) {
      await play.cancel(purchaseToken, { isFinal: false });
    }
  };

  return async (signal) => {
    const { receivedMessages } = pullSchema.parse(
      await call('pull', { maxMessages }, signal),
    );
    const done: string[] = [];
    let failed: { error: unknown } | undefined;
    // One after the other, as two can be about the same purchase.
    for (const { ackId, message } of receivedMessages) {
      try {
        await apply(message.data);
        done.push(ackId);
      } catch (error) {
        failed = { error };
      }
    }
    // Pub/Sub sends the others again.
    if (done.length > 0) await call('acknowledge', { ackIds: done });
    if (failed) throw failed.error;
    return receivedMessages.length;
  };
}

// Reads until stopped, and runs [hourly] between two batches, so only one read runs at a time. Returns the stop.
export function startNotifications(
  read: ReadNotifications,
  hourly: (read: ReadNotifications) => Promise<void>,
  logger: FastifyBaseLogger,
): () => Promise<void> {
  const controller = new AbortController();
  const { signal } = controller;
  const readUntilStopped = async () => read(signal);
  // A call, so the type checker does not take it to stay as the loop saw it.
  const isStopped = () => signal.aborted;

  const run = async () => {
    let hourlyAt = Date.now() + hourMs;
    while (!isStopped()) {
      try {
        await readUntilStopped();
        if (Date.now() >= hourlyAt) {
          hourlyAt = Date.now() + hourMs;
          await hourly(readUntilStopped);
        }
      } catch (error) {
        // The stop ends a read that waits, which is no failure.
        if (isStopped()) return;
        logger.error({ error }, 'Notifications failed');
        // A failed message comes again, so [hourly] waits for it.
        hourlyAt = Date.now() + hourMs;
        await wait(retryMs, undefined, { signal }).catch(() => undefined);
      }
    }
  };
  const done = run();

  return async () => {
    controller.abort();
    await done;
  };
}

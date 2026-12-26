import type { Plan, PurchaseReport } from '../../contracts/purchase';
import type { Database } from '../../db';
import type { Entitlement } from './entitlement';
import type { PlayApi, PlayPurchase, Stop } from './play-api';

import { and, eq, ne, sql } from 'drizzle-orm';

import {
  lifetimeProductId,
  subscriptionProductId,
} from '../../contracts/purchase';
import { purchases, users } from '../../db/schemas';
import { AppError } from '../../lib/errors';
import { entitlementOf, hasAccess } from './entitlement';

export interface PurchaseDependencies {
  database: Database;
  // Undefined without `PLAY_BILLING_SERVICE_ACCOUNT`, such as for local work.
  play: PlayApi | undefined;
}

const takenError = () =>
  new AppError(
    'PURCHASE_TAKEN',
    'This purchase belongs to another account',
    409,
  );

const productOf = (plan: Plan) =>
  plan === 'lifetime' ? lifetimeProductId : subscriptionProductId;

// Saves what Google says about [token] for [userId]. A revoked purchase stays revoked, as Google later calls it only expired. False when the token belongs to another user.
export async function savePurchase(
  database: Database,
  userId: string,
  token: string,
  purchase: PlayPurchase,
): Promise<boolean> {
  const { plan, status, paidUntil, isRenewing, replacedToken } = purchase;
  const state = { plan, status, paidUntil, isRenewing };
  const saved = await database
    .insert(purchases)
    .values({ purchaseToken: token, userId, ...state })
    .onConflictDoUpdate({
      target: purchases.purchaseToken,
      set: {
        ...state,
        status: sql`case when ${purchases.status} = 'revoked' then ${purchases.status} else excluded.status end`,
      },
      setWhere: eq(purchases.userId, userId),
    })
    .returning({ userId: purchases.userId });
  if (saved.length === 0) return false;

  // The old one stops counting once the new one is paid.
  if (replacedToken !== undefined && hasAccess(purchase)) {
    await database
      .delete(purchases)
      .where(
        and(
          eq(purchases.purchaseToken, replacedToken),
          eq(purchases.userId, userId),
        ),
      );
  }
  return true;
}

export const findAccount = async (database: Database, userId: string) =>
  database.query.users.findFirst({
    columns: { id: true, blockedAt: true },
    where: eq(users.id, userId),
  });

// Saves [purchase] for [userId] and acknowledges it once it gives access, as Google refunds one that is not. False when the token belongs to another user.
export async function keepPurchase(
  database: Database,
  play: PlayApi,
  userId: string,
  { productId, purchaseToken }: PurchaseReport,
  purchase: PlayPurchase,
): Promise<boolean> {
  if (!(await savePurchase(database, userId, purchaseToken, purchase))) {
    return false;
  }
  if (!purchase.isAcknowledged && hasAccess(purchase)) {
    await play.acknowledge(productId, purchaseToken);
  }
  return true;
}

// Checks a purchase the app reports and gives it to [userId].
export async function linkPurchase(
  { database, play }: PurchaseDependencies,
  userId: string,
  report: PurchaseReport,
): Promise<void> {
  if (!play) throw new Error('PLAY_BILLING_SERVICE_ACCOUNT is not set');
  const purchase = await play.getPurchase(
    report.productId,
    report.purchaseToken,
  );
  if (!purchase) {
    throw new AppError(
      'PURCHASE_NOT_FOUND',
      'Google Play does not know this purchase',
      400,
    );
  }
  // Bought by another account that is still there. A deleted one frees it, so a restore works.
  const { accountId } = purchase;
  if (
    accountId !== undefined &&
    accountId !== userId &&
    (await findAccount(database, accountId))
  ) {
    throw takenError();
  }
  if (!(await keepPurchase(database, play, userId, report, purchase))) {
    throw takenError();
  }
}

// What [userId] has paid for. A purchase whose paid time has passed is read from Google again, in case its notification was lost.
export async function getEntitlement(
  { database, play }: PurchaseDependencies,
  userId: string,
): Promise<Entitlement | null> {
  const read = async () =>
    database.query.purchases.findMany({
      where: eq(purchases.userId, userId),
    });
  const [user, stored] = await Promise.all([
    database.query.users.findFirst({
      columns: { proGrantedAt: true },
      where: eq(users.id, userId),
    }),
    read(),
  ]);
  const stale = stored.filter(
    ({ status, paidUntil }) =>
      (status === 'active' || status === 'grace' || status === 'canceled') &&
      paidUntil !== null &&
      paidUntil.getTime() < Date.now(),
  );
  const isRead = play !== undefined && stale.length > 0;
  if (isRead) {
    await Promise.all(
      stale.map(async ({ plan, purchaseToken }) => {
        const purchase = await play.getPurchase(productOf(plan), purchaseToken);
        if (purchase) {
          await savePurchase(database, userId, purchaseToken, purchase);
        } else {
          await database
            .update(purchases)
            .set({ status: 'expired', isRenewing: false })
            .where(eq(purchases.purchaseToken, purchaseToken));
        }
      }),
    );
  }
  return entitlementOf(
    (user?.proGrantedAt ?? null) !== null,
    isRead ? await read() : stored,
  );
}

// Stops each subscription of [userId] that still renews, as the account can no longer use it. Google is asked first, as it refuses a second cancel.
export async function stopRenewals(
  { database, play }: PurchaseDependencies,
  userId: string,
  stop: Stop,
): Promise<void> {
  if (!play) return;
  const subscriptions = await database.query.purchases.findMany({
    columns: { purchaseToken: true },
    where: and(eq(purchases.userId, userId), ne(purchases.plan, 'lifetime')),
  });
  await Promise.all(
    subscriptions.map(async ({ purchaseToken }) => {
      const purchase = await play.getPurchase(
        subscriptionProductId,
        purchaseToken,
      );
      if (purchase?.isRenewing === true) {
        await play.cancel(purchaseToken, stop);
      }
    }),
  );
}

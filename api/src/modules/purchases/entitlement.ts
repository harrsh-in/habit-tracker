import type { Plan, PurchaseStatus } from '../../contracts/purchase';

// The server does not know the time zone of the phone, and the phone locks at its own midnight.
const midnightMarginMs = 24 * 60 * 60 * 1000;

// Paid until `paidUntil`. Pending is not paid yet, and a hold, a pause or a refund locks at once.
const paidStatuses = new Set<PurchaseStatus>([
  'active',
  'grace',
  'canceled',
  'expired',
]);

// What the app gets to know, and what decides about sync.
export interface Entitlement {
  plan: Plan;
  status: PurchaseStatus;
  paidUntil: Date | null;
  // A subscription still renews, so it can charge again.
  isRenewing: boolean;
}

type Purchase = Entitlement;

export const hasAccess = ({ plan, status, paidUntil }: Purchase) =>
  paidStatuses.has(status) &&
  (plan === 'lifetime' ||
    (paidUntil?.getTime() ?? 0) + midnightMarginMs > Date.now());

const rank = (purchase: Purchase) => {
  if (hasAccess(purchase)) return 2;
  return purchase.status === 'pending' ? 1 : 0;
};
const end = ({ plan, paidUntil }: Purchase) =>
  plan === 'lifetime' ? Number.MAX_SAFE_INTEGER : (paidUntil?.getTime() ?? 0);

// The purchase that counts: one with access, else a pending one, and the one that lasts longest.
export function entitlementOf(
  isGranted: boolean,
  purchases: Purchase[],
): Entitlement | null {
  const isRenewing = purchases.some(
    (purchase) =>
      purchase.isRenewing &&
      purchase.status !== 'revoked' &&
      purchase.status !== 'expired',
  );
  if (isGranted) {
    return { plan: 'lifetime', status: 'active', paidUntil: null, isRenewing };
  }
  const [best] = purchases.toSorted(
    (first, second) => rank(second) - rank(first) || end(second) - end(first),
  );
  if (!best) return null;
  const { plan, status, paidUntil } = best;
  return { plan, status, paidUntil, isRenewing };
}

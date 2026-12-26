import { z } from 'zod';

import { textUpTo } from './limits';

// The products of Play Console.
export const subscriptionProductId = 'pro';
export const lifetimeProductId = 'pro_lifetime';

// The base plans of the subscription.
export const basePlanSchema = z.enum(['monthly', 'yearly']);
export const planSchema = z.enum([...basePlanSchema.options, 'lifetime']);

export const purchaseStatusSchema = z.enum([
  'pending',
  'active',
  'grace',
  'canceled',
  'on_hold',
  'paused',
  'expired',
  // Refunded or taken back.
  'revoked',
]);

export const purchaseSchema = z.object({
  productId: z.enum([subscriptionProductId, lifetimeProductId]),
  // Far longer than the tokens of Google Play.
  purchaseToken: textUpTo(2000).min(1),
});

export type Plan = z.infer<typeof planSchema>;
export type PurchaseStatus = z.infer<typeof purchaseStatusSchema>;
export type PurchaseReport = z.infer<typeof purchaseSchema>;
export type ProductId = PurchaseReport['productId'];

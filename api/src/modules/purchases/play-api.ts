import type { Plan, ProductId, PurchaseStatus } from '../../contracts/purchase';
import type { ServiceAccount } from '../../lib/google-api';

import { z } from 'zod';

import {
  basePlanSchema,
  lifetimeProductId,
  purchaseStatusSchema,
  subscriptionProductId,
} from '../../contracts/purchase';
import { appPackage } from '../../lib/app-package';
import { createGoogleFetch } from '../../lib/google-api';

const base = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${appPackage}/purchases`;

// Google answers with one of these for a token it does not know, or no longer keeps.
const unknownTokenStatuses = new Set([400, 404, 410]);

// The states of a subscription and of a one-time purchase.
const statuses = new Map<string, PurchaseStatus>([
  ['SUBSCRIPTION_STATE_PENDING', 'pending'],
  ['SUBSCRIPTION_STATE_ACTIVE', 'active'],
  ['SUBSCRIPTION_STATE_IN_GRACE_PERIOD', 'grace'],
  ['SUBSCRIPTION_STATE_CANCELED', 'canceled'],
  ['SUBSCRIPTION_STATE_ON_HOLD', 'on_hold'],
  ['SUBSCRIPTION_STATE_PAUSED', 'paused'],
  ['SUBSCRIPTION_STATE_EXPIRED', 'expired'],
  ['SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED', 'expired'],
  ['PURCHASED', 'active'],
  ['PENDING', 'pending'],
  ['CANCELLED', 'revoked'],
]);

const statusSchema = z
  .string()
  .transform((state) => statuses.get(state))
  .pipe(purchaseStatusSchema);
const acknowledgedSchema = z
  .string()
  .optional()
  .transform((state) => state === 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED');
// The app gives Google the user id. A purchase made outside the app has none.
const accountIdSchema = z.uuid().optional().catch(undefined);

export interface PlayPurchase {
  plan: Plan;
  status: PurchaseStatus;
  paidUntil: Date | null;
  isRenewing: boolean;
  isAcknowledged: boolean;
  accountId: string | undefined;
  // The token this one takes the place of, such as after a change of the plan.
  replacedToken: string | undefined;
}

// A change of the plan in the app is immediate, so there is one line.
const subscriptionSchema = z
  .object({
    subscriptionState: statusSchema,
    acknowledgementState: acknowledgedSchema,
    linkedPurchaseToken: z.string().optional(),
    externalAccountIdentifiers: z
      .object({ obfuscatedExternalAccountId: accountIdSchema })
      .optional(),
    lineItems: z.tuple(
      [
        z.object({
          productId: z.literal(subscriptionProductId),
          expiryTime: z.coerce.date().optional(),
          // Kept as sent, as only `true` counts. The name is the one of Google.
          autoRenewingPlan: z
            .object({ autoRenewEnabled: z.unknown() })
            .optional(),
          offerDetails: z.object({ basePlanId: basePlanSchema }),
        }),
      ],
      z.unknown(),
    ),
  })
  .transform((answer): PlayPurchase => {
    const [line] = answer.lineItems;
    return {
      plan: line.offerDetails.basePlanId,
      status: answer.subscriptionState,
      paidUntil: line.expiryTime ?? null,
      isRenewing: line.autoRenewingPlan?.autoRenewEnabled === true,
      isAcknowledged: answer.acknowledgementState,
      accountId: answer.externalAccountIdentifiers?.obfuscatedExternalAccountId,
      replacedToken: answer.linkedPurchaseToken,
    };
  });

const lifetimeSchema = z
  .object({
    purchaseStateContext: z.object({ purchaseState: statusSchema }),
    acknowledgementState: acknowledgedSchema,
    obfuscatedExternalAccountId: accountIdSchema,
    productLineItem: z.tuple(
      [z.object({ productId: z.literal(lifetimeProductId) })],
      z.unknown(),
    ),
  })
  .transform((answer): PlayPurchase => ({
    plan: 'lifetime',
    status: answer.purchaseStateContext.purchaseState,
    paidUntil: null,
    isRenewing: false,
    isAcknowledged: answer.acknowledgementState,
    accountId: answer.obfuscatedExternalAccountId,
    replacedToken: undefined,
  }));

// A final stop cannot be turned on again in Google Play.
export interface Stop {
  isFinal: boolean;
}

export interface PlayApi {
  // Null when Google does not know the token.
  getPurchase: (
    productId: ProductId,
    token: string,
  ) => Promise<PlayPurchase | null>;
  acknowledge: (productId: ProductId, token: string) => Promise<void>;
  // Stops the renewal of a subscription. The paid time stays.
  cancel: (token: string, stop: Stop) => Promise<void>;
}

const failed = ({ status }: Response) =>
  new Error(`Google Play answered ${status}`);

export function createPlayApi(credentials: ServiceAccount): PlayApi {
  const googleFetch = createGoogleFetch(
    credentials,
    'https://www.googleapis.com/auth/androidpublisher',
  );

  return {
    getPurchase: async (productId, token) => {
      const isLifetime = productId === lifetimeProductId;
      const resource = isLifetime ? 'productsv2' : 'subscriptionsv2';
      const response = await googleFetch(
        `${base}/${resource}/tokens/${encodeURIComponent(token)}`,
      );
      if (unknownTokenStatuses.has(response.status)) return null;
      if (!response.ok) throw failed(response);
      const schema = isLifetime ? lifetimeSchema : subscriptionSchema;
      return schema.parse(await response.json());
    },
    acknowledge: async (productId, token) => {
      const resource =
        productId === lifetimeProductId ? 'products' : 'subscriptions';
      const response = await googleFetch(
        `${base}/${resource}/${productId}/tokens/${encodeURIComponent(token)}:acknowledge`,
        {},
      );
      if (!response.ok) throw failed(response);
    },
    cancel: async (token, { isFinal }) => {
      const cancellationType = isFinal
        ? 'DEVELOPER_REQUESTED_STOP_PAYMENTS'
        : 'USER_REQUESTED_STOP_RENEWALS';
      const response = await googleFetch(
        `${base}/subscriptionsv2/tokens/${encodeURIComponent(token)}:cancel`,
        { cancellationContext: { cancellationType } },
      );
      if (!response.ok) throw failed(response);
    },
  };
}

import { randomUUID } from 'node:crypto';

import { z } from 'zod';

import { appPackage } from '../lib/app-package';

// Stands in for `google-auth-library`, so no key is signed and no token is asked for.
export const googleAuthLibrary = {
  JWT: class {
    getAccessToken = async () => Promise.resolve({ token: 'access' });
  },
};

// The key of a service account that nobody has.
export const testCredentials = {
  client_email: 'a@example.com',
  private_key: 'k',
};

const inDays = (days: number) =>
  new Date(Date.now() + days * 86_400_000).toISOString();

export const subscription = (
  state: string,
  { days = 30, accountId = '', replacedToken = '' } = {},
) => ({
  subscriptionState: `SUBSCRIPTION_STATE_${state}`,
  acknowledgementState: 'ACKNOWLEDGEMENT_STATE_PENDING',
  externalAccountIdentifiers: { obfuscatedExternalAccountId: accountId },
  ...(replacedToken && { linkedPurchaseToken: replacedToken }),
  lineItems: [
    {
      productId: 'pro',
      expiryTime: inDays(days),
      // The name is the one of Google.
      autoRenewingPlan: Object.fromEntries([
        ['autoRenewEnabled', state !== 'CANCELED'],
      ]),
      offerDetails: { basePlanId: 'yearly' },
    },
  ],
});

export const lifetime = (purchaseState: string, accountId = '') => ({
  purchaseStateContext: { purchaseState },
  acknowledgementState: 'ACKNOWLEDGEMENT_STATE_PENDING',
  obfuscatedExternalAccountId: accountId,
  productLineItem: [{ productId: 'pro_lifetime' }],
});

const confirmationSchema = z.object({ ackIds: z.array(z.string()) });
const cancelSchema = z.object({
  cancellationContext: z.object({ cancellationType: z.string() }),
});

// Google Play and Pub/Sub behind a fake `fetch`.
export function createFakeGoogle() {
  // What Google Play answers for each token.
  const purchases = new Map<string, object>();
  // The purchases that were acknowledged.
  const acknowledged: string[] = [];
  // Each stopped renewal, as its token and the kind of the stop.
  const canceled: [string, string][] = [];
  // The messages that wait in Pub/Sub, and the ones that were confirmed.
  const waiting: object[] = [];
  const confirmed: string[] = [];
  const down = new Set<'play' | 'pubsub'>();

  const answerPubSub = (url: string, body: string) => {
    if (url.endsWith(':pull')) {
      return Response.json({ receivedMessages: waiting.splice(0) });
    }
    confirmed.push(...confirmationSchema.parse(JSON.parse(body)).ackIds);
    return Response.json({});
  };
  const answerPlay = (url: string, method: string, body: string) => {
    const path = url.split('/tokens/')[1] ?? '';
    if (path.endsWith(':cancel')) {
      const { cancellationContext } = cancelSchema.parse(JSON.parse(body));
      canceled.push([
        path.slice(0, -':cancel'.length),
        cancellationContext.cancellationType,
      ]);
      return new Response('');
    }
    if (method === 'POST') {
      acknowledged.push(url.slice(url.indexOf('/purchases/')));
      return new Response('');
    }
    const answer = purchases.get(path);
    return answer ? Response.json(answer) : new Response('', { status: 404 });
  };

  // Puts [text] into Pub/Sub and gives the id that confirms it.
  const send = (text: string) => {
    const ackId = randomUUID();
    waiting.push({
      ackId,
      message: { data: Buffer.from(text).toString('base64') },
    });
    return ackId;
  };

  return {
    purchases,
    acknowledged,
    canceled,
    confirmed,
    down,
    send,
    // A notification of Google Play about [content].
    notify: (content: object) =>
      send(JSON.stringify({ packageName: appPackage, ...content })),
    fetch: async (
      url: string,
      { method, body }: { method: string; body: string | null },
    ) => {
      const isPubSub = url.startsWith('https://pubsub.');
      if (down.has(isPubSub ? 'pubsub' : 'play')) {
        return Promise.resolve(new Response('', { status: 503 }));
      }
      return Promise.resolve(
        isPubSub
          ? answerPubSub(url, body ?? '')
          : answerPlay(url, method, body ?? ''),
      );
    },
  };
}

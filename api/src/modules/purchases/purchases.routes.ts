import type { Auth } from '../auth/auth';
import type { PurchaseDependencies } from './purchases.service';
import type { FastifyPluginAsync, FastifyRequest } from 'fastify';

import rateLimit from '@fastify/rate-limit';

import { purchaseSchema } from '../../contracts/purchase';
import { parseInput } from '../../lib/parse-input';
import { perMinute } from '../../lib/per-minute';
import { requireUser } from '../auth/require-user';
import { getEntitlement, linkPurchase } from './purchases.service';

// A purchase token and a product id.
const maxBodyBytes = 10_000;

// The app reports a purchase once, and reads the state at each start.
const maxRequestsPerMinute = 30;

export const purchaseRoutes: FastifyPluginAsync<
  PurchaseDependencies & { auth: Auth }
> = async (fastify, { auth, database, play }) => {
  requireUser(fastify, auth);
  await fastify.register(rateLimit, {
    ...perMinute(maxRequestsPerMinute),
    keyGenerator: ({ userId }) => userId,
  });

  const answer = async ({ userId }: FastifyRequest) => ({
    entitlement: await getEntitlement({ database, play }, userId),
  });

  fastify.get('/entitlement', answer);

  fastify.post('/', { bodyLimit: maxBodyBytes }, async (request) => {
    await linkPurchase(
      { database, play },
      request.userId,
      parseInput(purchaseSchema, request.body),
    );
    return answer(request);
  });
};

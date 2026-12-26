import type { PurchaseDependencies } from './purchases.service';
import type { FastifyInstance } from 'fastify';

import { AppError } from '../../lib/errors';
import { hasAccess } from './entitlement';
import { getEntitlement } from './purchases.service';

// Lets only users with Pro reach the routes of this plugin. Goes after `requireUser`, which says who it is.
export function requirePro(
  fastify: FastifyInstance,
  dependencies: PurchaseDependencies,
): void {
  // Not `onRequest`: the rate limit of a route runs there, and has to come first.
  fastify.addHook('preParsing', async ({ userId }) => {
    const entitlement = await getEntitlement(dependencies, userId);
    if (!entitlement || !hasAccess(entitlement)) {
      throw new AppError('PRO_REQUIRED', 'Nudge Pro is needed to sync', 403);
    }
  });
}

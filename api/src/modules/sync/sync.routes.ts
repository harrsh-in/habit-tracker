import type { Auth } from '../auth/auth';
import type { PurchaseDependencies } from '../purchases/purchases.service';
import type { FastifyPluginAsync } from 'fastify';

import { countRows, pullSchema, pushSchema } from '../../contracts/sync';
import { parseInput } from '../../lib/parse-input';
import { limitPerUser, requireUser } from '../auth/require-user';
import { requirePro } from '../purchases/require-pro';
import { pullChanges } from './pull.service';
import { pushChanges } from './push.service';

// A full push whose notes are all emojis of many bytes.
const maxBodyBytes = 4_000_000;

// A first sync of a year of 20 habits is about 30 requests, and the app waits when a longer one reaches the limit.
const maxRequestsPerMinute = 120;

export const syncRoutes: FastifyPluginAsync<
  PurchaseDependencies & { auth: Auth }
> = async (fastify, { auth, database, play }) => {
  requireUser(fastify, auth);
  requirePro(fastify, { database, play });
  await limitPerUser(fastify, maxRequestsPerMinute);

  fastify.post('/push', { bodyLimit: maxBodyBytes }, async (request) => {
    const report = await pushChanges(
      database,
      request.userId,
      parseInput(pushSchema, request.body),
    );
    if (countRows(report.rejected) > 0) {
      request.log.warn({ rejected: report.rejected }, 'Rows were not saved');
    }
    return report;
  });

  fastify.get('/pull', async (request) =>
    pullChanges(
      database,
      request.userId,
      parseInput(pullSchema, request.query),
    ),
  );
};

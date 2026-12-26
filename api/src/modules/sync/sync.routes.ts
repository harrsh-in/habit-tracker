import type { Database } from '../../db';
import type { Auth } from '../auth/auth';
import type { FastifyPluginAsync } from 'fastify';

import rateLimit from '@fastify/rate-limit';

import { pullSchema, pushSchema } from '../../contracts/sync';
import { parseInput } from '../../lib/parse-input';
import { requireUser } from '../auth/require-user';
import { pullChanges } from './pull.service';
import { pushChanges } from './push.service';

// A full push whose notes are all emojis of many bytes.
const maxBodyBytes = 4_000_000;

// A first sync of a year of 20 habits is about 30 requests, and the app waits when a longer one reaches the limit. Counted in memory, as losing the counts does no harm.
const maxRequestsPerMinute = 120;

export const syncRoutes: FastifyPluginAsync<{
  auth: Auth;
  database: Database;
}> = async (fastify, { auth, database }) => {
  requireUser(fastify, auth);
  await fastify.register(rateLimit, {
    max: maxRequestsPerMinute,
    timeWindow: '1 minute',
    keyGenerator: ({ userId }) => userId,
  });

  fastify.post('/push', { bodyLimit: maxBodyBytes }, async (request) => {
    const report = await pushChanges(
      database,
      request.userId,
      parseInput(pushSchema, request.body),
    );
    if (Object.values(report.rejected).flat().length > 0) {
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

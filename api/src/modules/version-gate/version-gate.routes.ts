import type { VersionGate } from '../../contracts/version-gate';
import type { FastifyPluginAsync } from 'fastify';

import rateLimit from '@fastify/rate-limit';

import { noStore } from '../../lib/no-store';
import { perMinute } from '../../lib/per-minute';

// Each app asks at its start and each time it comes back, and many phones can share one address.
const maxRequestsPerMinute = 60;

// Public: the app asks before any login.
export const versionGateRoutes: FastifyPluginAsync<{
  versionGate: VersionGate;
}> = async (fastify, { versionGate }) => {
  await fastify.register(rateLimit, perMinute(maxRequestsPerMinute));

  fastify.get('/app-config', async (_request, reply) =>
    reply.headers(noStore).send(versionGate),
  );
};

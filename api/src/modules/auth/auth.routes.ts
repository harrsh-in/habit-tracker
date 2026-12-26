import type { Auth } from './auth';
import type { FastifyPluginCallback } from 'fastify';

import { createHash } from 'node:crypto';

import { fromNodeHeaders } from 'better-auth/node';

import { noStore } from '../../lib/no-store';
import { requestHashHeader } from '../integrity/integrity-check';
import { clientIpHeader } from './auth';

// Far more than any form of the app sends.
const maxBodyBytes = 10_000;

export const authRoutes: FastifyPluginCallback<{ auth: Auth }> = (
  fastify,
  { auth },
  done,
) => {
  // Better Auth parses the body itself, so it gets the text as it came.
  fastify.removeContentTypeParser('application/json');
  fastify.addContentTypeParser(
    'application/json',
    { parseAs: 'string' },
    (_request, body, parsed) => {
      parsed(null, body);
    },
  );

  fastify.route<{ Body: string | undefined }>({
    method: ['GET', 'POST'],
    url: '/api/auth/*',
    bodyLimit: maxBodyBytes,
    handler: async (request, reply) => {
      const headers = fromNodeHeaders(request.headers);
      headers.set(clientIpHeader, request.ip);
      // What the app put into its proof for Google, taken from what arrived, so a client cannot fake it.
      headers.set(
        requestHashHeader,
        createHash('sha256')
          .update(`${request.url}\n${request.body ?? ''}`)
          .digest('hex'),
      );
      reply.headers(noStore);

      return auth.handler(
        new Request(new URL(request.url, auth.options.baseURL), {
          method: request.method,
          headers,
          body: request.body ?? null,
        }),
      );
    },
  });
  done();
};

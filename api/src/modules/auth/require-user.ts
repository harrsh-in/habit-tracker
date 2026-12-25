import type { Auth } from './auth';
import type { FastifyInstance } from 'fastify';

import { fromNodeHeaders } from 'better-auth/node';

import { AppError } from '../../lib/errors';

declare module 'fastify' {
  interface FastifyRequest {
    // Empty outside the routes that `requireUser` guards.
    userId: string;
  }
}

// Lets only signed-in users reach the routes of this plugin.
export function requireUser(fastify: FastifyInstance, auth: Auth): void {
  fastify.decorateRequest('userId', '');
  fastify.addHook('onRequest', async (request, reply) => {
    reply.header('cache-control', 'no-store');
    const session = await auth.api.getSession({
      headers: fromNodeHeaders(request.headers),
    });
    if (!session) throw new AppError('UNAUTHORIZED', 'Log in first', 401);

    request.setDecorator('userId', session.user.id);
  });
}

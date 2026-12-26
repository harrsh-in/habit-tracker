import type { FastifyError, FastifyReply, FastifyRequest } from 'fastify';

import { isAPIError } from 'better-auth/api';

// An expected failure. Its message is safe to show to a user.
export class AppError extends Error {
  readonly code: string;
  readonly statusCode: number;

  constructor(code: string, message: string, statusCode: number) {
    super(message);
    this.code = code;
    this.statusCode = statusCode;
  }
}

// Answers in the shape of Better Auth, so the app reads one kind of error. The text of any other error stays in the log, as it can hold SQL and what the user typed.
export async function handleError(
  error: FastifyError,
  request: FastifyRequest,
  reply: FastifyReply,
): Promise<FastifyReply> {
  const { statusCode = 500, code, message } = error;
  if (statusCode < 500) {
    // An error of Better Auth keeps its code, and more, in its body.
    const body = isAPIError(error) ? error.body : { code, message };
    return reply.code(statusCode).send(body);
  }

  request.log.error({ error }, 'Request failed');
  return reply
    .code(500)
    .send({ code: 'INTERNAL_ERROR', message: 'Something went wrong' });
}

import type { ApiEnv } from '../../config';
import type { FastifyBaseLogger } from 'fastify';

import { z } from 'zod';

import { appPackage } from '../../lib/app-package';

// What the app sends, and what the auth route sets from the request it got.
export const integrityTokenHeader = 'x-integrity-token';
export const requestHashHeader = 'x-request-hash';

// Longer than a slow request takes, and too short to keep a token for later.
const maxAgeMs = 5 * 60_000;

// The verdict of a real app, from Google Play, on a real phone.
const verdictSchema = z.object({
  requestDetails: z.object({
    requestPackageName: z.literal(appPackage),
    requestHash: z.string(),
    timestampMillis: z.coerce.number(),
  }),
  appIntegrity: z.object({
    appRecognitionVerdict: z.literal('PLAY_RECOGNIZED'),
  }),
  deviceIntegrity: z.object({
    deviceRecognitionVerdict: z
      .array(z.string())
      .refine((verdicts) => verdicts.includes('MEETS_DEVICE_INTEGRITY')),
  }),
  accountDetails: z.object({ appLicensingVerdict: z.literal('LICENSED') }),
});

// What Google read from a token, or null when it did not make the token. Throws when Google cannot be asked.
export type DecodeToken = (token: string) => Promise<unknown>;

// False when the request must be refused.
export type CheckIntegrity = (
  path: string,
  headers: Headers | undefined,
) => Promise<boolean>;

interface IntegrityDependencies {
  mode: ApiEnv['PLAY_INTEGRITY_MODE'];
  decodeToken: DecodeToken | undefined;
  logger: FastifyBaseLogger;
}

// The part of the verdict that is not good, or undefined.
function findProblem(
  payload: unknown,
  requestHash: string | null,
): string | undefined {
  const verdict = verdictSchema.safeParse(payload);
  if (!verdict.success) return verdict.error.issues[0]?.path.join('.');

  const { requestDetails } = verdict.data;
  if (requestDetails.requestHash !== requestHash) return 'requestHash';
  if (Date.now() - requestDetails.timestampMillis > maxAgeMs) return 'age';
  return undefined;
}

export function createIntegrityCheck({
  mode,
  decodeToken,
  logger,
}: IntegrityDependencies): CheckIntegrity {
  return async (path, headers) => {
    if (mode === 'off' || !decodeToken) return true;

    const token = headers?.get(integrityTokenHeader) ?? '';
    let problem: string | undefined = 'no token';
    if (token.length > 0) {
      try {
        const payload = await decodeToken(token);
        problem = findProblem(payload, headers?.get(requestHashHeader) ?? null);
      } catch (error) {
        // An outage of Google, or a used up quota, must not lock everybody out.
        logger.warn({ error, path }, 'Integrity check was skipped');
        return true;
      }
    }
    if (problem === undefined) return true;

    logger.warn({ path, problem }, 'Integrity check failed');
    return mode === 'log';
  };
}

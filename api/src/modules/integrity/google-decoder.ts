import type { ApiEnv } from '../../config';
import type { DecodeToken } from './integrity-check';

import { JWT } from 'google-auth-library';
import { z } from 'zod';

import { appPackage } from './app-package';

const url = `https://playintegrity.googleapis.com/v1/${appPackage}:decodeIntegrityToken`;
// The login waits for this.
const timeoutMs = 5000;

const answerSchema = z.object({ tokenPayloadExternal: z.looseObject({}) });

// Only Google can read a token of the app.
export function createGoogleDecoder(
  credentials: NonNullable<ApiEnv['PLAY_INTEGRITY_SERVICE_ACCOUNT']>,
): DecodeToken {
  const client = new JWT({
    email: credentials.client_email,
    key: credentials.private_key,
    scopes: ['https://www.googleapis.com/auth/playintegrity'],
  });

  return async (integrityToken) => {
    const { token } = await client.getAccessToken();
    const response = await fetch(url, {
      method: 'POST',
      headers: {
        authorization: `Bearer ${String(token)}`,
        'content-type': 'application/json',
      },
      body: JSON.stringify({ integrityToken }),
      signal: AbortSignal.timeout(timeoutMs),
    });
    // Google answers 400 for a token it did not make.
    if (response.status === 400) return null;
    if (!response.ok) {
      throw new Error(`Play Integrity answered ${response.status}`);
    }

    return answerSchema.parse(await response.json()).tokenPayloadExternal;
  };
}

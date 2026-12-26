import type { ServiceAccount } from '../../lib/google-api';
import type { DecodeToken } from './integrity-check';

import { z } from 'zod';

import { appPackage } from '../../lib/app-package';
import { createGoogleFetch } from '../../lib/google-api';

const url = `https://playintegrity.googleapis.com/v1/${appPackage}:decodeIntegrityToken`;

const answerSchema = z.object({ tokenPayloadExternal: z.looseObject({}) });

// Only Google can read a token of the app.
export function createGoogleDecoder(credentials: ServiceAccount): DecodeToken {
  const googleFetch = createGoogleFetch(
    credentials,
    'https://www.googleapis.com/auth/playintegrity',
  );

  return async (integrityToken) => {
    const response = await googleFetch(url, { integrityToken });
    // Google answers 400 for a token it did not make.
    if (response.status === 400) return null;
    if (!response.ok) {
      throw new Error(`Play Integrity answered ${response.status}`);
    }

    return answerSchema.parse(await response.json()).tokenPayloadExternal;
  };
}

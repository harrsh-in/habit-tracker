import type { ApiEnv } from '../config';

import { JWT } from 'google-auth-library';

export type ServiceAccount = NonNullable<
  ApiEnv['PLAY_INTEGRITY_SERVICE_ACCOUNT']
>;

// A login and a purchase wait for the answer.
const timeoutMs = 5000;

// Asks a Google API as the service account: a GET, or a POST with [body].
export function createGoogleFetch(credentials: ServiceAccount, scope: string) {
  const client = new JWT({
    email: credentials.client_email,
    key: credentials.private_key,
    scopes: [scope],
  });

  return async (url: string, body?: object): Promise<Response> => {
    const { token } = await client.getAccessToken();
    return fetch(url, {
      method: body ? 'POST' : 'GET',
      headers: {
        authorization: `Bearer ${String(token)}`,
        'content-type': 'application/json',
      },
      body: body ? JSON.stringify(body) : null,
      signal: AbortSignal.timeout(timeoutMs),
    });
  };
}

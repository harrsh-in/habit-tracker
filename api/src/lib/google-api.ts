import type { ApiEnv } from '../config';

import { JWT } from 'google-auth-library';

export type ServiceAccount = NonNullable<
  ApiEnv['PLAY_INTEGRITY_SERVICE_ACCOUNT']
>;

// A login and a purchase wait for the answer.
const defaultTimeoutMs = 5000;

// For each of the three tries of the library to get an access token. It has no limit of its own, and all later requests wait for the one that hangs.
const tokenTimeoutMs = 2000;

// Asks a Google API as the service account: a GET, or a POST with [body]. [signal] stops it early.
export function createGoogleFetch(
  credentials: ServiceAccount,
  scope: string,
  timeoutMs = defaultTimeoutMs,
) {
  const client = new JWT({
    email: credentials.client_email,
    key: credentials.private_key,
    scopes: [scope],
    transporterOptions: { timeout: tokenTimeoutMs },
  });

  return async (
    url: string,
    body?: object,
    signal?: AbortSignal,
  ): Promise<Response> => {
    const { token } = await client.getAccessToken();
    const timeout = AbortSignal.timeout(timeoutMs);
    return fetch(url, {
      method: body ? 'POST' : 'GET',
      headers: {
        authorization: `Bearer ${String(token)}`,
        'content-type': 'application/json',
      },
      body: body ? JSON.stringify(body) : null,
      signal: signal ? AbortSignal.any([signal, timeout]) : timeout,
    });
  };
}

import { afterEach, expect, it, vi } from 'vitest';

import { createGoogleDecoder } from './google-decoder';

vi.mock('google-auth-library', () => ({
  JWT: class {
    getAccessToken = async () => Promise.resolve({ token: 'access' });
  },
}));

const decode = createGoogleDecoder({
  client_email: 'nudge@example.com',
  private_key: 'key',
});
const answerWith = (response: Response) =>
  vi.stubGlobal('fetch', async () => Promise.resolve(response));

afterEach(() => vi.unstubAllGlobals());

it('gives what Google read from a token', async () => {
  const payload = { appIntegrity: {} };
  answerWith(Response.json({ tokenPayloadExternal: payload }));
  expect(await decode('token')).toEqual(payload);
});

it('gives null for a token Google did not make', async () => {
  answerWith(new Response('', { status: 400 }));
  expect(await decode('token')).toBeNull();
});

it('throws when Google cannot answer', async () => {
  answerWith(new Response('', { status: 429 }));
  await expect(decode('token')).rejects.toThrow('429');
});

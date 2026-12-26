import { expect, it, vi } from 'vitest';

import { testCredentials } from '../test/fake-google';
import { createGoogleFetch } from './google-api';

const createClient = vi.hoisted(() => vi.fn());
vi.mock('google-auth-library', () => ({ JWT: createClient }));

it('does not wait for ever for an access token', () => {
  createGoogleFetch(testCredentials, 'scope');
  expect(createClient).toHaveBeenCalledWith(
    expect.objectContaining({ transporterOptions: { timeout: 2000 } }),
  );
});

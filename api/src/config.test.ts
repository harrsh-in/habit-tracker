import { describe, expect, it } from 'vitest';

import { parseEnv } from './config';

const source = {
  DATABASE_URL: 'postgres://localhost/nudge',
  REDIS_URL: 'redis://localhost',
  BETTER_AUTH_URL: 'http://localhost:8000',
  BETTER_AUTH_SECRET: 'a-secret-that-is-only-used-in-tests',
  RESEND_API_KEY: 'key',
  EMAIL_FROM: 'nudge@example.com',
  TURNSTILE_SECRET_KEY: 'key',
  TURNSTILE_SITE_KEY: 'key',
};

describe('parseEnv', () => {
  it('refuses an address without https', () => {
    expect(() => parseEnv(source)).toThrow('Must start with https://');
  });

  it('allows it for local work', () => {
    const env = parseEnv({ ...source, ALLOW_INSECURE_ORIGINS: 'true' });
    expect(env.BETTER_AUTH_URL).toBe(source.BETTER_AUTH_URL);
  });
});

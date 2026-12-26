import type { VersionGate } from '../../contracts/version-gate';

import { describe, expect, it } from 'vitest';

import { buildTestApp } from '../../test/build-test-app';

const gate = { minAndroidVersion: '3.0.0', isForceUpdateEnabled: true };
const android = (version: string) => ({
  'x-app-platform': 'android',
  'x-app-version': version,
});

const ask = async (
  url: string,
  headers: Record<string, string>,
  versionGate: VersionGate = gate,
) => {
  const { app } = buildTestApp(
    undefined,
    undefined,
    undefined,
    undefined,
    versionGate,
  );
  const response = await app.inject({ url, headers });
  await app.close();
  return response;
};

describe('the version gate', () => {
  it('is public, for an old app too', async () => {
    const response = await ask('/app-config', android('1.0.0'));

    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual(gate);
  });

  it.each(['/sync/pull?after=0', '/api/auth/get-session'])(
    'refuses an old app on %s',
    async (url) => {
      const response = await ask(url, android('2.9.9+3'));

      expect(response.statusCode).toBe(426);
      expect(response.json()).toMatchObject({ code: 'FORCE_UPDATE_REQUIRED' });
    },
  );

  it.each([
    ['the oldest one allowed', android('3.0.0')],
    ['a newer one', android('3.1.0')],
    ['no version', {}],
    ['a broken version', android('old')],
    ['another platform', { ...android('1.0.0'), 'x-app-platform': 'ios' }],
  ])('lets %s through', async (_name, headers) => {
    expect((await ask('/api/auth/get-session', headers)).statusCode).toBe(200);
  });

  it.each(['/live', '/turnstile'])(
    'never refuses an old app on %s',
    async (url) => {
      expect((await ask(url, android('1.0.0'))).statusCode).toBe(200);
    },
  );

  it('refuses nobody until it is turned on', async () => {
    const response = await ask('/api/auth/get-session', android('1.0.0'), {
      ...gate,
      isForceUpdateEnabled: false,
    });

    expect(response.statusCode).toBe(200);
  });
});

import { describe, expect, it } from 'vitest';

import { buildApp } from './app';

describe('buildApp', () => {
  it('answers the liveness probe', async () => {
    const app = buildApp();
    const response = await app.inject({ method: 'GET', url: '/live' });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual({ status: 'ok' });
    await app.close();
  });
});

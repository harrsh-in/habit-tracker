import { PGlite } from '@electric-sql/pglite';
import { drizzle } from 'drizzle-orm/pglite';
import { describe, expect, it } from 'vitest';

import { databaseOptions } from '../../db';
import { buildTestApp } from '../../test/build-test-app';

describe('GET /health', () => {
  it('works until Postgres stops, and has a limit', async () => {
    const client = new PGlite();
    const { app } = buildTestApp(drizzle({ client, ...databaseOptions }));
    const readStatus = async () => (await app.inject('/health')).statusCode;

    expect(await readStatus()).toBe(200);
    await client.close();
    expect(await readStatus()).toBe(500);

    await Promise.all(Array.from({ length: 28 }, readStatus));
    expect(await readStatus()).toBe(429);
    await app.close();
  });
});

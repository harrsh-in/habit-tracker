import type { PushBatch } from '../../contracts/sync';

import { randomBytes } from 'node:crypto';

import { PGlite } from '@electric-sql/pglite';
import { drizzle } from 'drizzle-orm/pglite';
import { migrate } from 'drizzle-orm/pglite/migrator';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { databaseOptions } from '../../db';
import { users } from '../../db/schemas';
import { buildTestApp } from '../../test/build-test-app';

const category = {
  categoryId: 'other',
  name: 'Other',
  icon: 'Shapes',
  color: 0xffcc4d33,
  createdAt: '1970-01-01T00:00:00.013Z',
  updatedAt: '1970-01-01T00:00:00.000Z',
  deletedAt: null,
};
const action = {
  actionId: '00000000-0000-4000-8000-000000000001',
  categoryId: 'other',
  title: 'Run',
  kind: 'habit',
  status: 'active',
  priority: 4,
  startDate: '2026-12-24',
  endDate: null,
  scheduledTime: '09:05',
  reminder: 'alarm',
  recurrenceRule: { type: 'times', count: 3, period: 'week' },
  valueType: 'numeric',
  target: 2.5,
  unit: 'km',
  updatedAt: '2026-12-24T10:00:00.123Z',
  deletedAt: null,
};
const dayEntry = {
  actionId: action.actionId,
  date: '2026-12-24',
  status: 'done',
  note: 'Easy',
  amount: 3,
  target: 2.5,
  updatedAt: '2026-12-24T10:00:00.123Z',
  deletedAt: null,
};
const activity = {
  activityId: '00000000-0000-4000-8000-000000000002',
  actionId: action.actionId,
  date: '2026-12-24',
  status: 'done',
  amount: 3,
  changedAt: '2026-12-24T10:00:00.123Z',
};
const nothing = {
  categories: [],
  actions: [],
  actionEntries: [],
  activities: [],
};
const everything = {
  categories: [category],
  actions: [action],
  actionEntries: [dayEntry],
  activities: [activity],
};
const strangerId = '00000000-0000-4000-8000-000000000009';

interface PulledPage extends PushBatch {
  change: number;
  hasMore: boolean;
}

describe('sync routes', () => {
  const client = new PGlite();
  const database = drizzle({ client, ...databaseOptions });
  const { app, auth, emails } = buildTestApp(database);
  let userCount = 0;
  let token: string;

  const logIn = async () => {
    userCount += 1;
    const email = `user-${userCount}@example.com`;
    await auth.api.signUpEmail({
      body: { name: 'Asha', email, password: 'First-password-1' },
    });
    const otp = /\d{6}/u.exec(emails.at(-1)?.text ?? '')?.[0] ?? '';
    const { headers, response } = await auth.api.verifyEmailOTP({
      body: { email, otp },
      returnHeaders: true,
    });
    await database
      .insert(users)
      .values({ id: response.user.id, name: 'Asha', email });
    return String(headers.get('set-auth-token'));
  };
  const push = async (batch: object) =>
    app.inject({
      method: 'POST',
      url: '/sync/push',
      payload: { ...nothing, ...batch },
      headers: { authorization: `Bearer ${token}` },
    });
  const pull = async (after: number | string) =>
    app.inject({
      url: `/sync/pull?after=${after}`,
      headers: { authorization: `Bearer ${token}` },
    });
  const pullPage = async (after: number) =>
    (await pull(after)).json<PulledPage>();
  const pullPages = async (after: number): Promise<PulledPage[]> => {
    const page = await pullPage(after);
    return page.hasMore ? [page, ...(await pullPages(page.change))] : [page];
  };

  beforeAll(async () => migrate(database, { migrationsFolder: 'drizzle' }));
  beforeEach(async () => {
    token = await logIn();
  });
  afterAll(async () => {
    await app.close();
    await client.close();
  });

  it.each([
    ['POST', '/sync/push'],
    ['GET', '/sync/pull?after=0'],
  ] as const)('refuses %s %s without a session', async (method, url) => {
    const response = await app.inject({ method, url });
    expect(response.statusCode).toBe(401);
    expect(response.json()).toMatchObject({ code: 'UNAUTHORIZED' });
  });

  it('gives back every row as it was sent', async () => {
    const pushed = await push(everything);
    expect(pushed.json()).toEqual({ change: 1, rejected: nothing });
    expect(await pullPage(0)).toEqual({
      ...everything,
      change: 1,
      hasMore: false,
    });
    expect(await pullPage(1)).toEqual({
      ...nothing,
      change: 1,
      hasMore: false,
    });
  });

  it('keeps the last write, also when an older one comes later', async () => {
    const at = (updatedAt: string, note: string) => ({
      actionEntries: [{ ...dayEntry, updatedAt, note }],
    });
    await push(everything);
    await push(at('2026-12-24T12:00:00.000Z', 'Newer'));
    await push(at('2026-12-24T11:00:00.000Z', 'Older'));

    expect(await pullPage(1)).toMatchObject({
      change: 3,
      actionEntries: [{ note: 'Newer' }],
    });
    // The older one changed nothing, so there is nothing to read after the newer one.
    expect(await pullPage(2)).toMatchObject(nothing);
  });

  it('does not send a row again that was pushed twice', async () => {
    await push(everything);
    await push(everything);
    expect(await pullPage(1)).toMatchObject(nothing);
  });

  it('keeps the rows of two users apart, also with the same ids', async () => {
    await push(everything);
    token = await logIn();
    expect(await pullPage(0)).toMatchObject({ ...nothing, change: 0 });

    await push({ ...everything, categories: [{ ...category, name: 'Mine' }] });
    expect(await pullPage(0)).toMatchObject({ categories: [{ name: 'Mine' }] });
  });

  it('reports the rows it cannot save and saves the rest', async () => {
    const response = await push({
      categories: [{ ...category, name: '' }, category],
      actions: [
        action,
        { ...action, actionId: strangerId, categoryId: 'gone' },
      ],
      actionEntries: [{ ...dayEntry, actionId: strangerId }, dayEntry],
      activities: ['broken', activity],
    });

    expect(response.json()).toMatchObject({
      rejected: {
        categories: [0],
        actions: [1],
        actionEntries: [0],
        activities: [0],
      },
    });
    expect(await pullPage(0)).toMatchObject(everything);
  });

  it('refuses only the rows with a value that Postgres cannot store', async () => {
    const longId = randomBytes(5000).toString('hex');
    const response = await push({
      categories: [
        { ...category, categoryId: longId },
        { ...category, icon: '\0' },
        { ...category, name: 'A\0' },
        category,
      ],
      actions: [{ ...action, categoryId: '\0' }, action],
      actionEntries: [
        { ...dayEntry, date: '0000-01-01' },
        { ...dayEntry, updatedAt: '0000-01-01T00:00:00.000Z' },
        dayEntry,
      ],
    });

    expect(response.json()).toMatchObject({
      rejected: { categories: [0, 1, 2], actions: [0], actionEntries: [0, 1] },
    });
  });

  it('pages a long history without a gap, each action before its entries', async () => {
    const days = Array.from({ length: 1200 }, (_day, index) => ({
      ...dayEntry,
      date: new Date(Date.UTC(2020, 0, 1 + index)).toISOString().slice(0, 10),
    }));
    await push({ categories: [category], actions: [action] });
    await Promise.all(
      [0, 400, 800].map(async (start) =>
        push({ actionEntries: days.slice(start, start + 400) }),
      ),
    );
    // Moves the category and the action behind all of their entries.
    const updatedAt = '2026-12-25T00:00:00.000Z';
    await push({
      categories: [{ ...category, updatedAt }],
      actions: [{ ...action, updatedAt }],
    });

    const pages = await pullPages(0);

    expect(pages.map((page) => page.change)).toEqual([2, 3, 5]);
    expect(pages[0]).toMatchObject({
      categories: [{ updatedAt }],
      actions: [{ updatedAt }],
    });
    const pulledDays = pages.flatMap((page) => page.actionEntries);
    expect(pulledDays).toHaveLength(days.length);
    expect(pulledDays).toEqual(expect.arrayContaining(days));
  });

  it('refuses a push of more than 500 rows', async () => {
    const activities = Array.from({ length: 501 }, () => activity);
    const response = await push({ activities });
    expect(response.statusCode).toBe(400);
    expect(response.json()).toMatchObject({ code: 'VALIDATION_ERROR' });
  });

  it.each(['', '-1', '1.5', 'soon'])(
    'refuses to pull after "%s"',
    async (after) => {
      expect((await pull(after)).statusCode).toBe(400);
    },
  );

  it('limits the requests of one user only', async () => {
    const responses = await Promise.all(
      Array.from({ length: 121 }, async () => pull('soon')),
    );
    expect(
      responses.filter(({ statusCode }) => statusCode === 429),
    ).toHaveLength(1);

    token = await logIn();
    expect((await pull(0)).statusCode).toBe(200);
  });
});

import { getTableColumns } from 'drizzle-orm';
import { describe, expect, it } from 'vitest';

import { actions } from '../db/schemas';
import { actionSchema } from './action';

const action = {
  actionId: '00000000-0000-4000-8000-000000000001',
  categoryId: 'other',
  title: 'Run',
  kind: 'habit',
  status: 'active',
  priority: 4,
  startDate: '2026-12-24',
  endDate: '2026-12-24',
  scheduledTime: '09:05',
  reminder: 'alarm',
  recurrenceRule: { type: 'times', count: 3, period: 'week' },
  valueType: 'numeric',
  target: 2.5,
  unit: 'km',
  updatedAt: '2026-12-24T10:00:00.123Z',
  deletedAt: null,
};

describe('actionSchema', () => {
  it('has the columns of the table, without the ones the server sets', () => {
    expect(
      [...Object.keys(actionSchema.shape), 'userId', 'syncedAt'].sort(),
    ).toEqual(Object.keys(getTableColumns(actions)).sort());
  });

  it('accepts what the app stores', () => {
    expect(actionSchema.parse(action)).toEqual(action);
  });

  it.each([
    ['an end before the start', { endDate: '2026-12-23' }],
    ['a reminder without a time', { scheduledTime: null }],
    ['a time with seconds', { scheduledTime: '09:05:00' }],
    ['a numeric action without a unit', { unit: null }],
    ['a target without numeric', { valueType: 'yes_no' }],
    ['an unknown priority', { priority: 5 }],
  ])('refuses %s', (_label, change) => {
    expect(actionSchema.safeParse({ ...action, ...change }).success).toBe(
      false,
    );
  });
});

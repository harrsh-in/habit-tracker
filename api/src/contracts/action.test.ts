import { describe, expect, it } from 'vitest';

import { action } from '../test/rows';
import { actionSchema } from './action';

describe('actionSchema', () => {
  it('accepts what the app stores', () => {
    const ending = { ...action, endDate: action.startDate };
    expect(actionSchema.parse(ending)).toEqual({
      ...ending,
      updatedAt: new Date(action.updatedAt),
    });
  });

  it.each([
    ['an end before the start', { endDate: '2026-12-23' }],
    ['a reminder without a time', { scheduledTime: null }],
    ['a time with seconds', { scheduledTime: '09:05:00' }],
    ['a target without a unit', { unit: null }],
    ['a unit without a target', { target: null }],
    ['an unknown priority', { priority: 5 }],
    ['a title over 50 characters', { title: 'a'.repeat(51) }],
    ['a unit over 20 characters', { unit: 'a'.repeat(21) }],
    ['a target over 1 crore', { target: 10_000_000.01 }],
  ])('refuses %s', (_label, change) => {
    expect(actionSchema.safeParse({ ...action, ...change }).success).toBe(
      false,
    );
  });
});

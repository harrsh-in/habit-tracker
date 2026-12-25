import { describe, expect, it } from 'vitest';

import { entrySchema } from './entry';

const dayEntry = {
  actionId: '00000000-0000-4000-8000-000000000001',
  date: '2026-12-24',
  status: 'done',
  // One visible character each, as the app counts them, but 7 code units.
  note: '👩‍💻'.repeat(200),
  amount: 10_000_000,
  target: 10_000_000,
  updatedAt: '2026-12-24T10:00:00.123Z',
  deletedAt: null,
};

describe('entrySchema', () => {
  it('accepts the largest values of the app', () => {
    expect(entrySchema.parse(dayEntry)).toEqual({
      ...dayEntry,
      updatedAt: new Date(dayEntry.updatedAt),
    });
  });

  it.each([
    ['a note over 200 characters', { note: 'a'.repeat(201) }],
    ['a note with a NUL', { note: '\0' }],
    ['a number over 1 crore', { amount: 10_000_000.01 }],
    ['a target over 1 crore', { target: 10_000_000.01 }],
    ['a number without a target', { target: null }],
  ])('refuses %s', (_label, change) => {
    expect(entrySchema.safeParse({ ...dayEntry, ...change }).success).toBe(
      false,
    );
  });
});

import { describe, expect, it } from 'vitest';

import { dayEntry } from '../test/rows';
import { entrySchema } from './entry';

const largest = {
  ...dayEntry,
  // One visible character each, as the app counts them, but 7 code units.
  note: '👩‍💻'.repeat(200),
  amount: 10_000_000,
  target: 10_000_000,
};

describe('entrySchema', () => {
  it('accepts the largest values of the app', () => {
    expect(entrySchema.parse(largest)).toEqual({
      ...largest,
      updatedAt: new Date(largest.updatedAt),
    });
  });

  it.each([
    ['a note over 200 characters', { note: 'a'.repeat(201) }],
    ['a note with a NUL', { note: '\0' }],
    ['a number over 1 crore', { amount: 10_000_000.01 }],
    ['a target over 1 crore', { target: 10_000_000.01 }],
    ['a number without a target', { target: null }],
  ])('refuses %s', (_label, change) => {
    expect(entrySchema.safeParse({ ...largest, ...change }).success).toBe(
      false,
    );
  });
});

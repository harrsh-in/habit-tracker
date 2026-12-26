import { expect, it } from 'vitest';

import { category } from '../test/rows';
import { categorySchema } from './category';

it.each([
  [30, true],
  [31, false],
])('takes a name of %s characters: %s', (length, isTaken) => {
  const named = { ...category, name: 'a'.repeat(length) };
  expect(categorySchema.safeParse(named).success).toBe(isTaken);
});

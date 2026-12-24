import { expect, it } from 'vitest';

import { categorySchema } from './category';

it.each([
  [30, true],
  [31, false],
])('takes a name of %s characters: %s', (length, isTaken) => {
  const category = {
    categoryId: 'other',
    name: 'a'.repeat(length),
    icon: 'Shapes',
    color: 0xffcc4d33,
    createdAt: '1970-01-01T00:00:00.013Z',
    updatedAt: '1970-01-01T00:00:00.000Z',
    deletedAt: null,
  };
  expect(categorySchema.safeParse(category).success).toBe(isTaken);
});

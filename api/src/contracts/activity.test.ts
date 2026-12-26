import { expect, it } from 'vitest';

import { activity } from '../test/rows';
import { activitySchema } from './activity';

it.each([
  [10_000_000, true],
  [10_000_000.01, false],
])('takes the number %s: %s', (amount, isTaken) => {
  expect(activitySchema.safeParse({ ...activity, amount }).success).toBe(
    isTaken,
  );
});

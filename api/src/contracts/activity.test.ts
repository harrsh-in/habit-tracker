import { expect, it } from 'vitest';

import { activitySchema } from './activity';

it.each([
  [10_000_000, true],
  [10_000_000.01, false],
])('takes the number %s: %s', (amount, isTaken) => {
  const activity = {
    activityId: '00000000-0000-4000-8000-000000000002',
    actionId: '00000000-0000-4000-8000-000000000001',
    date: '2026-12-24',
    status: 'done',
    amount,
    changedAt: '2026-12-24T10:00:00.123Z',
  };
  expect(activitySchema.safeParse(activity).success).toBe(isTaken);
});

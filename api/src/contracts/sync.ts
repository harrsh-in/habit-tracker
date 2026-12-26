import { z } from 'zod';

import { dateSchema } from './dates';

// The most rows in one push, the same as `maxPushRows` in `mobile/lib/core/limits.dart`. A page of a pull has as many days, plus the rest of its last day.
export const maxRows = 500;

// Each row is checked on its own later, so one bad row does not stop the others.
const unchecked = z.array(z.unknown());

export const countRows = (byTable: Record<string, unknown[]>) =>
  Object.values(byTable).flat().length;

export const pushSchema = z
  .object({
    categories: unchecked,
    actions: unchecked,
    actionEntries: unchecked,
    activities: unchecked,
  })
  .refine((batch) => countRows(batch) <= maxRows, {
    error: `Must have at most ${maxRows} rows`,
  });

export type PushBatch = z.infer<typeof pushSchema>;

export const pullSchema = z.object({
  // The `change` of the last pull, or 0 for everything.
  after: z.string().regex(/^\d+$/u).transform(Number).pipe(z.int()),
  // The `before` of the last page, with the same `after`: only older days come.
  before: dateSchema.optional(),
});

export type PullQuery = z.infer<typeof pullSchema>;

import { z } from 'zod';

// The most rows in one push, the same as `maxPushRows` in `mobile/lib/core/limits.dart`. A page of a pull is as large, so it always has room for a whole push.
export const maxRows = 500;

// Each row is checked on its own later, so one bad row does not stop the others.
const unchecked = z.array(z.unknown());

export const pushSchema = z
  .object({
    categories: unchecked,
    actions: unchecked,
    actionEntries: unchecked,
    activities: unchecked,
  })
  .refine((batch) => Object.values(batch).flat().length <= maxRows, {
    error: `Must have at most ${maxRows} rows`,
  });

export type PushBatch = z.infer<typeof pushSchema>;

export const pullSchema = z.object({
  // The `change` of the last pull, or 0 for everything.
  after: z.string().regex(/^\d+$/u).transform(Number).pipe(z.int()),
});

import { z } from 'zod';

import { dateSchema, momentSchema } from './dates';
import { maxAmount, noteMaxLength, textUpTo } from './limits';

export const entryStatusSchema = z.enum([
  'pending',
  'done',
  'failed',
  'skipped',
]);

// A row of the `action_entries` table as the app sends it. The server adds `userId` from the session and `change`.
export const entrySchema = z
  .object({
    actionId: z.uuidv4(),
    date: dateSchema,
    status: entryStatusSchema,
    note: textUpTo(noteMaxLength).nullable(),
    amount: z.number().nonnegative().max(maxAmount).nullable(),
    target: z.number().positive().max(maxAmount).nullable(),
    updatedAt: momentSchema,
    deletedAt: momentSchema.nullable(),
  })
  .refine(({ amount, target }) => (amount === null) === (target === null), {
    path: ['target'],
    error: 'A number needs the target it was judged by',
  });

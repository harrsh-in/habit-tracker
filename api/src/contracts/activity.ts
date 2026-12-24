import { z } from 'zod';

import { entryStatusSchema } from './entry';
import { maxAmount } from './limits';

// A row of the `activities` table as the app sends it. The server adds `userId` from the session and `syncedAt`.
export const activitySchema = z.object({
  activityId: z.uuidv4(),
  actionId: z.uuidv4(),
  date: z.iso.date(),
  status: entryStatusSchema,
  amount: z.number().nonnegative().max(maxAmount),
  changedAt: z.iso.datetime(),
});

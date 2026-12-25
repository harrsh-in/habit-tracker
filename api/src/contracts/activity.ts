import { z } from 'zod';

import { dateSchema, momentSchema } from './dates';
import { entryStatusSchema } from './entry';
import { maxAmount } from './limits';

// A row of the `activities` table as the app sends it. The server adds `userId` from the session and `change`.
export const activitySchema = z.object({
  activityId: z.uuidv4(),
  actionId: z.uuidv4(),
  date: dateSchema,
  status: entryStatusSchema,
  amount: z.number().nonnegative().max(maxAmount),
  changedAt: momentSchema,
});

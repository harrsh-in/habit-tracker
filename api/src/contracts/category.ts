import { z } from 'zod';

import { momentSchema } from './dates';
import { categoryNameMaxLength, textUpTo } from './limits';

// An id, which is text as the default categories have ids such as "other", or the name of an icon. All of the app are shorter, and Postgres cannot index a very long one.
export const categoryKeySchema = textUpTo(50).min(1);

// A row of the `categories` table as the app sends it. The server adds `userId` from the session and `change`.
export const categorySchema = z.object({
  categoryId: categoryKeySchema,
  name: textUpTo(categoryNameMaxLength).min(1),
  icon: categoryKeySchema,
  // An ARGB number.
  color: z.int().min(0).max(0xffffffff),
  createdAt: momentSchema,
  updatedAt: momentSchema,
  deletedAt: momentSchema.nullable(),
});

import { z } from 'zod';

import { categoryNameMaxLength, textUpTo } from './limits';

// A row of the `categories` table as the app sends it. The server adds `userId` from the session and `syncedAt`.
export const categorySchema = z.object({
  // Text, as the default categories have ids such as "other".
  categoryId: z.string().min(1),
  name: textUpTo(categoryNameMaxLength).min(1),
  icon: z.string().min(1),
  // An ARGB number.
  color: z.int().min(0).max(0xffffffff),
  createdAt: z.iso.datetime(),
  updatedAt: z.iso.datetime(),
  deletedAt: z.iso.datetime().nullable(),
});

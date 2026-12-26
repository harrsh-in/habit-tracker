import { z } from 'zod';

// Postgres has no year 0.
const hasYear = (text: string) => !text.startsWith('0000');

export const dateSchema = z.iso.date().refine(hasYear);

// Sent as text and read as the date that the database takes.
export const momentSchema = z.iso
  .datetime()
  .refine(hasYear)
  .transform((moment) => new Date(moment));

// When a row was last changed on the phone, and when it was deleted.
export const syncMoments = {
  updatedAt: momentSchema,
  deletedAt: momentSchema.nullable(),
};

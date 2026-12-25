import { z } from 'zod';

// Sent as text and read as the date that the database takes.
export const momentSchema = z.iso
  .datetime()
  .transform((moment) => new Date(moment));

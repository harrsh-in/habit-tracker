import { z } from 'zod';

export const actionKindSchema = z.enum(['habit', 'recurring', 'one_off']);
export const actionStatusSchema = z.enum([
  'active',
  'done',
  'skipped',
  'archived',
]);

// The unified Action from the PRD. The client creates the id offline.
export const actionSchema = z.object({
  id: z.uuidv4(),
  title: z.string().min(1),
  kind: actionKindSchema,
  scheduledDate: z.iso.date().nullable(),
  scheduledTime: z.iso.time().nullable(),
  recurrenceRule: z.string().nullable(),
  floorTarget: z.string().nullable(),
  status: actionStatusSchema,
  updatedAt: z.iso.datetime(),
  deletedAt: z.iso.datetime().nullable(),
});

export type Action = z.infer<typeof actionSchema>;

import { z } from 'zod';

import { categoryKeySchema } from './category';
import { dateSchema, momentSchema } from './dates';
import { maxAmount, textUpTo, titleMaxLength, unitMaxLength } from './limits';

// The names are the ones the app stores. The database makes its enums from these lists.
export const actionKindSchema = z.enum(['habit', 'recurring', 'oneOff']);
export const actionStatusSchema = z.enum(['active']);
export const actionReminderSchema = z.enum(['none', 'notification', 'alarm']);
export const actionValueTypeSchema = z.enum(['yes_no', 'numeric']);

// Written by `Recurrence.toRule` in `mobile/lib/core/recurrence.dart`, which explains the numbers in `days`.
const recurrenceRuleSchema = z.object({
  type: z.enum(['daily', 'weekdays', 'monthDates', 'yearly', 'times']),
  days: z.array(z.int()).optional(),
  count: z.int().positive().optional(),
  period: z.enum(['week', 'month', 'year']).optional(),
});

// A row of the `actions` table as the app sends it. The server adds `userId` from the session and `change`. The checks between fields are the ones of the table.
export const actionSchema = z
  .object({
    actionId: z.uuidv4(),
    categoryId: categoryKeySchema,
    title: textUpTo(titleMaxLength).min(1),
    kind: actionKindSchema,
    status: actionStatusSchema,
    priority: z.int().min(1).max(4),
    startDate: dateSchema,
    endDate: dateSchema.nullable(),
    // Hours and minutes only, as the app cannot read seconds.
    scheduledTime: z.iso.time({ precision: -1 }).nullable(),
    reminder: actionReminderSchema,
    recurrenceRule: recurrenceRuleSchema.nullable(),
    valueType: actionValueTypeSchema,
    target: z.number().positive().max(maxAmount).nullable(),
    unit: textUpTo(unitMaxLength).min(1).nullable(),
    updatedAt: momentSchema,
    deletedAt: momentSchema.nullable(),
  })
  .refine(
    ({ startDate, endDate }) => endDate === null || endDate >= startDate,
    {
      path: ['endDate'],
      error: 'Must not be before the start date',
    },
  )
  .refine(
    ({ reminder, scheduledTime }) =>
      reminder === 'none' || scheduledTime !== null,
    { path: ['scheduledTime'], error: 'A reminder needs a time' },
  )
  .refine(
    ({ valueType, target, unit }) =>
      [target, unit].every(
        (part) => (part !== null) === (valueType === 'numeric'),
      ),
    {
      path: ['target'],
      error: 'Only a numeric action has a target and a unit, and it needs both',
    },
  );

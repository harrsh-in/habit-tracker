import { sql } from 'drizzle-orm';
import {
  bigint,
  check,
  date,
  doublePrecision,
  foreignKey,
  index,
  jsonb,
  pgEnum,
  pgTable,
  primaryKey,
  smallint,
  text,
  time,
  timestamp,
  uuid,
} from 'drizzle-orm/pg-core';

import {
  actionKindSchema,
  actionReminderSchema,
  actionStatusSchema,
  actionValueTypeSchema,
} from '../../contracts/action';
import { entryStatusSchema } from '../../contracts/entry';
import { users } from './auth';

// The server copy of the tables in `mobile/lib/core/database.dart`, with the same column names. The app makes the ids, so every key starts with the user: nobody can reach or block a row of another user, not even with the same id.

// Milliseconds, as the app stores them, so a time that goes to the app and back stays equal.
const moment = () => timestamp({ withTimezone: true, precision: 3 });

// The number of the push that last saved the row. A pull reads by this and not by a time: a phone that was offline sends old times, and a push that waited for another one would save an older time than a phone has already read.
const change = bigint({ mode: 'number' }).notNull();

// `updatedAt` is the time on the phone, and the last one wins. A deleted row stays with `deletedAt`, so the other phones learn about it.
const syncColumns = {
  updatedAt: moment().notNull(),
  deletedAt: moment(),
  change,
};

const ownerId = () =>
  uuid()
    .notNull()
    .references(() => users.id, { onDelete: 'cascade' });

export const actionKind = pgEnum('action_kind', actionKindSchema.enum);
export const actionStatus = pgEnum('action_status', actionStatusSchema.enum);
export const actionReminder = pgEnum(
  'action_reminder',
  actionReminderSchema.enum,
);
export const actionValueType = pgEnum(
  'action_value_type',
  actionValueTypeSchema.enum,
);
export const entryStatus = pgEnum('entry_status', entryStatusSchema.enum);

// The number of the last push of each user. A push raises it first, which also makes the next push of that user wait.
export const syncCounters = pgTable('sync_counters', {
  userId: ownerId().primaryKey(),
  change,
});

export const categories = pgTable(
  'categories',
  {
    userId: ownerId(),
    // Text, because the default categories have ids such as "other", the same for every user.
    categoryId: text().notNull(),
    name: text().notNull(),
    icon: text().notNull(),
    // An ARGB number, which is too large for an integer.
    color: bigint({ mode: 'number' }).notNull(),
    // Set by the app, as it is also the order of the list.
    createdAt: moment().notNull(),
    ...syncColumns,
  },
  (table) => [primaryKey({ columns: [table.userId, table.categoryId] })],
);

export const actions = pgTable(
  'actions',
  {
    userId: ownerId(),
    actionId: uuid().notNull(),
    categoryId: text().notNull(),
    title: text().notNull(),
    kind: actionKind().notNull(),
    status: actionStatus().notNull(),
    priority: smallint().notNull(),
    // Dates and times of day have no time zone: 10:00 is 10:00 wherever the phone is.
    startDate: date().notNull(),
    endDate: date(),
    scheduledTime: time({ precision: 0 }),
    reminder: actionReminder().notNull(),
    recurrenceRule: jsonb(),
    valueType: actionValueType().notNull(),
    target: doublePrecision(),
    unit: text(),
    ...syncColumns,
  },
  (table) => [
    primaryKey({ columns: [table.userId, table.actionId] }),
    foreignKey({
      columns: [table.userId, table.categoryId],
      foreignColumns: [categories.userId, categories.categoryId],
    }),
    check('actions_priority_check', sql`${table.priority} between 1 and 4`),
    check(
      'actions_end_date_check',
      sql`${table.endDate} >= ${table.startDate}`,
    ),
    check(
      'actions_reminder_check',
      sql`${table.reminder} = 'none' or ${table.scheduledTime} is not null`,
    ),
    check(
      'actions_target_check',
      sql`case ${table.valueType} when 'numeric' then num_nulls(${table.target}, ${table.unit}) = 0 and ${table.target} > 0 else num_nonnulls(${table.target}, ${table.unit}) = 0 end`,
    ),
  ],
);

// One row per action and day. The day is the key and there is no `entryId`: two phones that mark the same day offline make two ids for one entry.
export const actionEntries = pgTable(
  'action_entries',
  {
    userId: uuid().notNull(),
    actionId: uuid().notNull(),
    date: date().notNull(),
    status: entryStatus().notNull(),
    note: text(),
    amount: doublePrecision(),
    // The target the amount was judged by, as the one of the action can change later.
    target: doublePrecision(),
    ...syncColumns,
  },
  (table) => [
    primaryKey({ columns: [table.userId, table.actionId, table.date] }),
    foreignKey({
      columns: [table.userId, table.actionId],
      foreignColumns: [actions.userId, actions.actionId],
    }).onDelete('cascade'),
    index().on(table.userId, table.change),
    check('action_entries_amount_check', sql`${table.amount} >= 0`),
    check(
      'action_entries_target_check',
      sql`num_nulls(${table.amount}, ${table.target}) <> 1`,
    ),
  ],
);

// The log of changes of an entry. Rows are only added.
export const activities = pgTable(
  'activities',
  {
    userId: uuid().notNull(),
    activityId: uuid().notNull(),
    actionId: uuid().notNull(),
    date: date().notNull(),
    status: entryStatus().notNull(),
    amount: doublePrecision().notNull(),
    changedAt: moment().notNull(),
    change,
  },
  (table) => [
    primaryKey({ columns: [table.userId, table.activityId] }),
    foreignKey({
      columns: [table.userId, table.actionId],
      foreignColumns: [actions.userId, actions.actionId],
    }).onDelete('cascade'),
    index().on(table.userId, table.actionId),
    index().on(table.userId, table.change),
    check('activities_amount_check', sql`${table.amount} >= 0`),
  ],
);

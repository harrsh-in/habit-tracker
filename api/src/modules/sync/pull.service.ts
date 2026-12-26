import type { PullQuery } from '../../contracts/sync';
import type { Database } from '../../db';

import { and, desc, eq, gt, gte, lt } from 'drizzle-orm';
import { unionAll } from 'drizzle-orm/pg-core';

import { maxRows } from '../../contracts/sync';
import {
  actionEntries,
  actions,
  activities,
  categories,
  syncCounters,
} from '../../db/schemas';

type DatedTable = typeof actionEntries | typeof activities;
type SyncedTable = DatedTable | typeof actions | typeof categories;

// What only the server needs.
const columns = { userId: false, change: false } as const;

// The newest days come first. Items and categories are not counted: every page has all that changed, so no result arrives without its item.
// The return type is inferred, because Drizzle builds it from the tables.
export async function pullChanges(
  database: Database,
  userId: string,
  { after, before }: PullQuery,
) {
  return database.transaction(
    async (transaction) => {
      const isNew = (table: SyncedTable) =>
        and(eq(table.userId, userId), gt(table.change, after));
      const isLeft = (table: DatedTable) =>
        and(
          isNew(table),
          before === undefined ? undefined : lt(table.date, before),
        );
      const daysLeft = (table: DatedTable) =>
        transaction
          .select({ date: table.date })
          .from(table)
          .where(isLeft(table));

      // The first row that does not fit. Its day still comes in full, so the next page starts at a whole day.
      const [overflow] = await unionAll(
        daysLeft(actionEntries),
        daysLeft(activities),
      )
        .orderBy(desc(actionEntries.date))
        .limit(1)
        .offset(maxRows);
      const [counter] = await transaction
        .select({ change: syncCounters.change })
        .from(syncCounters)
        .where(eq(syncCounters.userId, userId));
      const isOnPage = (table: DatedTable) =>
        and(isLeft(table), overflow && gte(table.date, overflow.date));

      const pageEntries = await transaction.query.actionEntries.findMany({
        columns,
        where: isOnPage(actionEntries),
      });
      const pageActivities = await transaction.query.activities.findMany({
        columns,
        where: isOnPage(activities),
      });
      const pageActions = await transaction.query.actions.findMany({
        columns,
        where: isNew(actions),
      });
      const pageCategories = await transaction.query.categories.findMany({
        columns,
        where: isNew(categories),
      });

      return {
        change: counter?.change ?? 0,
        before: overflow?.date ?? null,
        categories: pageCategories,
        actions: pageActions.map((action) => ({
          ...action,
          // The app cannot read the seconds that Postgres adds.
          scheduledTime: action.scheduledTime?.slice(0, 5) ?? null,
        })),
        actionEntries: pageEntries,
        activities: pageActivities,
      };
    },
    // Every query sees the same moment, so a push in between cannot move a row off the page.
    { isolationLevel: 'repeatable read', accessMode: 'read only' },
  );
}

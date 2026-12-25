import type { Database } from '../../db';

import { and, asc, eq, gt, inArray, lte, or } from 'drizzle-orm';
import { unionAll } from 'drizzle-orm/pg-core';

import { maxRows } from '../../contracts/sync';
import {
  actionEntries,
  actions,
  activities,
  categories,
  syncCounters,
} from '../../db/schemas';

type SyncedTable =
  typeof actionEntries | typeof actions | typeof activities | typeof categories;

// What only the server needs.
const columns = { userId: false, change: false } as const;

// The return type is inferred, because Drizzle builds it from the tables.
export async function pullChanges(
  database: Database,
  userId: string,
  after: number,
) {
  return database.transaction(
    async (transaction) => {
      const isNew = (table: SyncedTable) =>
        and(eq(table.userId, userId), gt(table.change, after));
      const newChanges = (table: SyncedTable) =>
        transaction
          .select({ change: table.change })
          .from(table)
          .where(isNew(table));

      // The first row that does not fit. The page ends before its push, as a push is never split.
      const [overflow] = await unionAll(
        newChanges(categories),
        newChanges(actions),
        newChanges(actionEntries),
        newChanges(activities),
      )
        .orderBy(asc(categories.change))
        .limit(1)
        .offset(maxRows);
      const [counter] = await transaction
        .select({ change: syncCounters.change })
        .from(syncCounters)
        .where(eq(syncCounters.userId, userId));
      const change = overflow ? overflow.change - 1 : (counter?.change ?? 0);
      const isOnPage = (table: SyncedTable) =>
        and(isNew(table), lte(table.change, change));

      const pageEntries = await transaction.query.actionEntries.findMany({
        columns,
        where: isOnPage(actionEntries),
      });
      const pageActivities = await transaction.query.activities.findMany({
        columns,
        where: isOnPage(activities),
      });
      // An action that was edited after its entries belongs to a later page. It comes now too, as the phone cannot save an entry without it. The same goes for a category.
      const pageActions = await transaction.query.actions.findMany({
        columns,
        where: and(
          isNew(actions),
          or(
            lte(actions.change, change),
            inArray(
              actions.actionId,
              [...pageEntries, ...pageActivities].map(
                ({ actionId }) => actionId,
              ),
            ),
          ),
        ),
      });
      const pageCategories = await transaction.query.categories.findMany({
        columns,
        where: and(
          isNew(categories),
          or(
            lte(categories.change, change),
            inArray(
              categories.categoryId,
              pageActions.map(({ categoryId }) => categoryId),
            ),
          ),
        ),
      });

      return {
        change,
        hasMore: overflow !== undefined,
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

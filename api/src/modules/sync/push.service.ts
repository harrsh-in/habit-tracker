import type { PushBatch } from '../../contracts/sync';
import type { Database } from '../../db';
import type { z } from 'zod';

import { and, eq, getTableColumns, inArray, sql } from 'drizzle-orm';
import { toSnakeCase } from 'drizzle-orm/casing';
import { getTableConfig } from 'drizzle-orm/pg-core';

import { actionSchema } from '../../contracts/action';
import { activitySchema } from '../../contracts/activity';
import { categorySchema } from '../../contracts/category';
import { entrySchema } from '../../contracts/entry';
import {
  actionEntries,
  actions,
  activities,
  categories,
  syncCounters,
} from '../../db/schemas';

interface PushReport {
  change: number;
  // The places in the batch of the rows that were not saved, by table.
  rejected: Record<keyof PushBatch, number[]>;
}

// Undefined for a row that breaks its contract, so the others keep their place.
const parseRows = <Row>(schema: z.ZodType<Row>, batch: unknown[]) =>
  batch.map((sent) => schema.safeParse(sent).data);

// Replaces a saved row only with a newer one. The same row sent again changes nothing.
const lastWriteWins = (
  table: typeof actionEntries | typeof actions | typeof categories,
) => ({
  target: getTableConfig(table).primaryKeys.flatMap((key) => key.columns),
  set: Object.fromEntries(
    Object.keys(getTableColumns(table)).map((key) => [
      key,
      sql`excluded.${sql.identifier(toSnakeCase(key))}`,
    ]),
  ),
  setWhere: sql`excluded.updated_at > ${table.updatedAt}`,
});

// Drizzle refuses an insert of no rows.
const insertAny = async <Row>(
  accepted: Row[],
  insert: (accepted: Row[]) => PromiseLike<unknown>,
) => {
  if (accepted.length > 0) await insert(accepted);
};

export async function pushChanges(
  database: Database,
  userId: string,
  batch: PushBatch,
): Promise<PushReport> {
  const sentCategories = parseRows(categorySchema, batch.categories);
  const sentActions = parseRows(actionSchema, batch.actions);
  const sentEntries = parseRows(entrySchema, batch.actionEntries);
  const sentActivities = parseRows(activitySchema, batch.activities);

  return database.transaction(async (transaction) => {
    // First, as it locks the counter: pushes of one user run one after the other, and a pull never sees a number before the ones below it.
    const [counter] = await transaction
      .insert(syncCounters)
      .values({ userId, change: 1 })
      .onConflictDoUpdate({
        target: syncCounters.userId,
        set: { change: sql`${syncCounters.change} + 1` },
      })
      .returning({ change: syncCounters.change });
    if (!counter) throw new Error('The sync counter was not saved');

    const { change } = counter;
    const rejected: PushReport['rejected'] = {
      categories: [],
      actions: [],
      actionEntries: [],
      activities: [],
    };
    const accept = <Row extends object>(
      name: keyof PushBatch,
      sent: (Row | undefined)[],
      hasParent: (candidate: Row) => boolean = () => true,
    ) =>
      sent.flatMap((candidate, index) => {
        if (candidate && hasParent(candidate)) {
          return [{ ...candidate, userId, change }];
        }
        rejected[name].push(index);
        return [];
      });

    // The ids among [sent] that the user has in [table], to check the rows that belong to them.
    const savedIds = async (
      table: typeof actions | typeof categories,
      column: typeof actions.actionId | typeof categories.categoryId,
      sent: string[],
    ) => {
      const saved = await transaction
        .select({ id: column })
        .from(table)
        .where(and(eq(table.userId, userId), inArray(column, sent)));
      return new Set(saved.map(({ id }) => id));
    };

    await insertAny(accept('categories', sentCategories), (accepted) =>
      transaction
        .insert(categories)
        .values(accepted)
        .onConflictDoUpdate(lastWriteWins(categories)),
    );

    const categoryIds = await savedIds(
      categories,
      categories.categoryId,
      sentActions.flatMap((action) => action?.categoryId ?? []),
    );
    await insertAny(
      accept('actions', sentActions, ({ categoryId }) =>
        categoryIds.has(categoryId),
      ),
      (accepted) =>
        transaction
          .insert(actions)
          .values(accepted)
          .onConflictDoUpdate(lastWriteWins(actions)),
    );

    const actionIds = await savedIds(
      actions,
      actions.actionId,
      [...sentEntries, ...sentActivities].flatMap(
        (child) => child?.actionId ?? [],
      ),
    );
    const hasAction = ({ actionId }: { actionId: string }) =>
      actionIds.has(actionId);
    await insertAny(
      accept('actionEntries', sentEntries, hasAction),
      (accepted) =>
        transaction
          .insert(actionEntries)
          .values(accepted)
          .onConflictDoUpdate(lastWriteWins(actionEntries)),
    );
    await insertAny(
      accept('activities', sentActivities, hasAction),
      (accepted) =>
        transaction.insert(activities).values(accepted).onConflictDoNothing(),
    );

    return { change, rejected };
  });
}

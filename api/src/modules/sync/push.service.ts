import type { PushBatch } from '../../contracts/sync';
import type { Database } from '../../db';
import type { z } from 'zod';

import { and, eq, getTableColumns, inArray, sql } from 'drizzle-orm';
import { toSnakeCase } from 'drizzle-orm/casing';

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
  set: Object.fromEntries(
    Object.keys(getTableColumns(table)).map((key) => [
      key,
      sql`excluded.${sql.identifier(toSnakeCase(key))}`,
    ]),
  ),
  setWhere: sql`excluded.updated_at > ${table.updatedAt}`,
});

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

    const newCategories = accept('categories', sentCategories);
    if (newCategories.length > 0) {
      await transaction
        .insert(categories)
        .values(newCategories)
        .onConflictDoUpdate({
          target: [categories.userId, categories.categoryId],
          ...lastWriteWins(categories),
        });
    }

    const savedCategories = await transaction
      .select({ categoryId: categories.categoryId })
      .from(categories)
      .where(
        and(
          eq(categories.userId, userId),
          inArray(
            categories.categoryId,
            sentActions.flatMap((action) => action?.categoryId ?? []),
          ),
        ),
      );
    const categoryIds = new Set(
      savedCategories.map(({ categoryId }) => categoryId),
    );
    const newActions = accept('actions', sentActions, ({ categoryId }) =>
      categoryIds.has(categoryId),
    );
    if (newActions.length > 0) {
      await transaction
        .insert(actions)
        .values(newActions)
        .onConflictDoUpdate({
          target: [actions.userId, actions.actionId],
          ...lastWriteWins(actions),
        });
    }

    const savedActions = await transaction
      .select({ actionId: actions.actionId })
      .from(actions)
      .where(
        and(
          eq(actions.userId, userId),
          inArray(
            actions.actionId,
            [...sentEntries, ...sentActivities].flatMap(
              (child) => child?.actionId ?? [],
            ),
          ),
        ),
      );
    const actionIds = new Set(savedActions.map(({ actionId }) => actionId));
    const hasAction = ({ actionId }: { actionId: string }) =>
      actionIds.has(actionId);
    const newEntries = accept('actionEntries', sentEntries, hasAction);
    if (newEntries.length > 0) {
      await transaction
        .insert(actionEntries)
        .values(newEntries)
        .onConflictDoUpdate({
          target: [
            actionEntries.userId,
            actionEntries.actionId,
            actionEntries.date,
          ],
          ...lastWriteWins(actionEntries),
        });
    }

    const newActivities = accept('activities', sentActivities, hasAction);
    if (newActivities.length > 0) {
      await transaction
        .insert(activities)
        .values(newActivities)
        .onConflictDoNothing();
    }

    return { change, rejected };
  });
}

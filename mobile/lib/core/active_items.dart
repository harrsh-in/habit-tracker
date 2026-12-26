import 'package:drift/drift.dart';
import 'package:nudge/core/database.dart';

// Items that are not deleted or locked, in Home order: by time (no time last), then priority, then title.
SimpleSelectStatement<$ActionsTable, ActionItem> activeItems(
  AppDatabase database,
) => database.select(database.actions)
  ..where(
    (action) =>
        action.deletedAt.isNull() &
        notExistsQuery(
          database.select(database.itemLocks)..where(
            (lock) => lock.actionId.equalsExp(action.actionId) & lock.isLocked,
          ),
        ),
  )
  ..orderBy([
    (action) =>
        OrderingTerm(expression: action.scheduledTime, nulls: NullsOrder.last),
    (action) => OrderingTerm.asc(action.priority),
    (action) => OrderingTerm.asc(action.title.lower()),
  ]);

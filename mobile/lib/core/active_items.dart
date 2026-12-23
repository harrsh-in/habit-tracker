import 'package:drift/drift.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';

// Items that are not deleted, in Home order: by time (no time last), then priority, then title.
SimpleSelectStatement<$ActionsTable, ActionItem> activeItems(
  AppDatabase database,
) => database.select(database.actions)
  ..where(
    (action) => action.deletedAt.isNull() & action.status.equals(activeStatus),
  )
  ..orderBy([
    (action) =>
        OrderingTerm(expression: action.scheduledTime, nulls: NullsOrder.last),
    (action) => OrderingTerm.asc(action.priority),
    (action) => OrderingTerm.asc(action.title.lower()),
  ]);

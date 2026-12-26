import 'package:drift/drift.dart';
import 'package:nudge/core/database.dart';

// Items that are not deleted, in Home order: by time (no time last), then priority, then title.
SimpleSelectStatement<$ActionsTable, ActionItem> liveItems(
  AppDatabase database,
) => database.select(database.actions)
  ..where((action) => action.deletedAt.isNull())
  ..orderBy([
    (action) =>
        OrderingTerm(expression: action.scheduledTime, nulls: NullsOrder.last),
    (action) => OrderingTerm.asc(action.priority),
    (action) => OrderingTerm.asc(action.title.lower()),
  ]);

// The ones a user can open.
SimpleSelectStatement<$ActionsTable, ActionItem> activeItems(
  AppDatabase database,
) => liveItems(database)..where((action) => _isLocked(database, action).not());

// The ones locked for a Free user.
SimpleSelectStatement<$ActionsTable, ActionItem> lockedItems(
  AppDatabase database,
) => liveItems(database)..where((action) => _isLocked(database, action));

Expression<bool> _isLocked(AppDatabase database, $ActionsTable action) =>
    existsQuery(
      database.select(database.itemLocks)..where(
        (lock) => lock.actionId.equalsExp(action.actionId) & lock.isLocked,
      ),
    );

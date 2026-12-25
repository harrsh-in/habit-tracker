import 'package:drift/drift.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:uuid/uuid.dart';

extension ActivityTime on Activity {
  DateTime get changed => DateTime.fromMillisecondsSinceEpoch(changedAt);
}

// The changes of [day] of the item [actionId], the latest first. By time, as the ones of another phone arrive later.
SimpleSelectStatement<$ActivitiesTable, Activity> activitiesOf(
  AppDatabase database,
  String actionId,
  DateTime day,
) => database.select(database.activities)
  ..where(
    (activity) =>
        activity.actionId.equals(actionId) & activity.date.equals(isoDate(day)),
  )
  ..orderBy([
    (activity) => OrderingTerm.desc(activity.changedAt),
    (activity) => OrderingTerm.desc(activity.rowId),
  ]);

// Logs what the entry of [day] holds now, unless its status and number are the same as last time. Call it after the write, in the same transaction: a write that comes first waits for one from a notification button, a read that comes first makes it fail.
Future<void> logActivity(
  AppDatabase database,
  String actionId,
  DateTime day,
) async {
  final entry =
      await (database.select(database.entries)..where(
            (entry) =>
                entry.actionId.equals(actionId) &
                entry.date.equals(isoDate(day)),
          ))
          .getSingleOrNull();
  final last = await (activitiesOf(
    database,
    actionId,
    day,
  )..limit(1)).getSingleOrNull();
  final status = ItemStatus.values.byName(
    entry?.status ?? ItemStatus.pending.name,
  );
  final amount = entry?.amount ?? 0;
  if (status == (last?.status ?? ItemStatus.pending) &&
      amount == (last?.amount ?? 0)) {
    return;
  }
  await database
      .into(database.activities)
      .insert(
        ActivitiesCompanion.insert(
          activityId: const Uuid().v4(),
          actionId: actionId,
          date: isoDate(day),
          status: status,
          amount: amount,
          changedAt: timestamp(),
        ),
      );
  final item = await (database.select(
    database.actions,
  )..where((action) => action.actionId.equals(actionId))).getSingle();
  logEvent(UsageEvent.statusChanged, {
    'status': status.name,
    'kind': item.kind.name,
    'has_target': item.target != null,
    'is_late': day.isBefore(today()),
  });
}

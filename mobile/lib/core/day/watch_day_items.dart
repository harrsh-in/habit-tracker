import 'package:drift/drift.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/active_items.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/recurrence.dart';

// Items on [date], in Home order. A single task shows on its own date. [today] also has the late ones, until the end of the day they are done on (user choice).
Stream<List<ActionItem>> watchDayItems(
  AppDatabase database, {
  required DateTime date,
  required DateTime today,
}) {
  final day = isoDate(date);
  // From the log, as `updatedAt` of the entry also moves when only its note changes.
  final changedToday = database.select(database.activities)
    ..where(
      (activity) =>
          activity.actionId.equalsExp(database.actions.actionId) &
          activity.date.equalsExp(database.actions.startDate) &
          activity.changedAt.isBiggerOrEqualValue(today.millisecondsSinceEpoch),
    );
  final doneBeforeToday = database.select(database.entries)
    ..where(
      (entry) =>
          entry.actionId.equalsExp(database.actions.actionId) &
          entry.date.equalsExp(database.actions.startDate) &
          entry.deletedAt.isNull() &
          entry.status.equals(ItemStatus.done.name) &
          notExistsQuery(changedToday),
    );
  final query = activeItems(database)
    ..where(
      (action) =>
          action.startDate.isSmallerOrEqualValue(day) &
          (action.endDate.isNull() | action.endDate.isBiggerOrEqualValue(day)) &
          (action.kind.equalsValue(ActionKind.oneOff).not() |
              action.startDate.equals(day) |
              (date == today
                  ? notExistsQuery(doneBeforeToday)
                  : const Constant(false))),
    );
  return query.watch().map(
    (items) => [
      for (final item in items)
        if (item.kind == ActionKind.oneOff ||
            Recurrence.fromRule(item.recurrenceRule).occursOn(date))
          item,
    ],
  );
}

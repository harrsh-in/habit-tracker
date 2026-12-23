import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/active_items.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/features/today/selected_date.dart';

extension ItemDay on ActionItem {
  // The day a row of the list on [date] is about. A late task keeps its own day.
  DateTime dayOn(DateTime date) =>
      kind == ActionKind.oneOff ? DateTime.parse(startDate) : date;
}

// Items on the selected date, in Home order. A single task shows on its own date. Today also has the late ones, until the end of the day they are done on (user choice).
final dayItemsProvider = StreamProvider<List<ActionItem>>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  final date = providerRef.watch(selectedDateProvider);
  final now = providerRef.watch(todayProvider);
  final selectedIsoDate = isoDate(date);
  final doneBeforeToday = database.select(database.entries)
    ..where(
      (entry) =>
          entry.actionId.equalsExp(database.actions.actionId) &
          entry.date.equalsExp(database.actions.startDate) &
          entry.deletedAt.isNull() &
          entry.status.equals(ItemStatus.done.name) &
          entry.updatedAt.isSmallerThanValue(now.millisecondsSinceEpoch),
    );
  final query = activeItems(database)
    ..where(
      (action) =>
          action.startDate.isSmallerOrEqualValue(selectedIsoDate) &
          (action.endDate.isNull() |
              action.endDate.isBiggerOrEqualValue(selectedIsoDate)) &
          (action.kind.equalsValue(ActionKind.oneOff).not() |
              action.startDate.equals(selectedIsoDate) |
              (date == now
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
});

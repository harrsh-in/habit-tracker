import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/features/today/selected_date.dart';

// Items on the selected date: by time (no time last), then priority, then title. A one-off task shows only on its start date.
final dayItemsProvider = StreamProvider<List<ActionItem>>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  final date = providerRef.watch(selectedDateProvider);
  final selectedIsoDate = isoDate(date);
  final query = database.select(database.actions)
    ..where(
      (action) =>
          action.deletedAt.isNull() &
          action.status.equals(activeStatus) &
          action.startDate.isSmallerOrEqualValue(selectedIsoDate) &
          (action.endDate.isNull() |
              action.endDate.isBiggerOrEqualValue(selectedIsoDate)),
    )
    ..orderBy([
      (action) => OrderingTerm(
        expression: action.scheduledTime,
        nulls: NullsOrder.last,
      ),
      (action) => OrderingTerm.asc(action.priority),
      (action) => OrderingTerm.asc(action.title.lower()),
    ]);
  return query.watch().map(
    (items) => [
      for (final item in items)
        if (item.kind == ActionKind.oneOff
            ? item.startDate == selectedIsoDate
            : Recurrence.fromRule(item.recurrenceRule).occursOn(date))
          item,
    ],
  );
});

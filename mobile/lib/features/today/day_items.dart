import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/active_items.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/features/today/selected_date.dart';

// Items on the selected date, in Home order. A one-off task shows only on its start date.
final dayItemsProvider = StreamProvider<List<ActionItem>>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  final date = providerRef.watch(selectedDateProvider);
  final selectedIsoDate = isoDate(date);
  final query = activeItems(database)
    ..where(
      (action) =>
          action.startDate.isSmallerOrEqualValue(selectedIsoDate) &
          (action.endDate.isNull() |
              action.endDate.isBiggerOrEqualValue(selectedIsoDate)),
    );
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

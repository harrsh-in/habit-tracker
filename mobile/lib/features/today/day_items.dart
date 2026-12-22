import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/features/today/selected_date.dart';

// Items on the selected date: by time (no time last), then priority, then
// title. A one-off task shows only on its start date.
final dayItemsProvider = StreamProvider<List<ActionItem>>((ref) {
  final db = ref.watch(databaseProvider);
  final date = ref.watch(selectedDateProvider);
  final iso = isoDate(date);
  final query = db.select(db.actions)
    ..where(
      (a) =>
          a.deletedAt.isNull() &
          a.status.equals(activeStatus) &
          a.startDate.isSmallerOrEqualValue(iso) &
          (a.endDate.isNull() | a.endDate.isBiggerOrEqualValue(iso)),
    )
    ..orderBy([
      (a) => OrderingTerm(expression: a.scheduledTime, nulls: NullsOrder.last),
      (a) => OrderingTerm.asc(a.priority),
      (a) => OrderingTerm.asc(a.title.lower()),
    ]);
  return query.watch().map(
    (items) => [
      for (final a in items)
        if (a.kind == oneOffKind
            ? a.startDate == iso
            : Recurrence.fromRule(a.recurrenceRule).occursOn(date))
          a,
    ],
  );
});

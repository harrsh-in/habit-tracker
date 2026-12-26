import 'package:drift/drift.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/repeat_type.dart';

// How far each "some days per period" item of [items] is in the week, month or year of [date], by item id.
Stream<Map<String, PeriodGoal>> watchPeriodGoals(
  AppDatabase database,
  List<ActionItem> items, {
  required DateTime date,
  required DateTime today,
}) {
  final periodItems = [
    for (final item in items)
      if (Recurrence.fromRule(item.recurrenceRule).type == RepeatType.times)
        item,
  ];
  if (periodItems.isEmpty) return Stream.value(const {});
  return (database.select(database.entries)..where(
        (entry) =>
            entry.actionId.isIn([
              for (final item in periodItems) item.actionId,
            ]) &
            entry.date.isBiggerOrEqualValue(oldestCountedDate(date)),
      ))
      .watch()
      .map(entriesByItem)
      .map(
        (entriesOf) => {
          for (final item in periodItems)
            item.actionId: HabitLog(
              item,
              entriesOf[item.actionId] ?? const [],
              today,
            ).goalOn(date),
        },
      );
}

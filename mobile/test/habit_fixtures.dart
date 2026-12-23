import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/limits.dart';
import 'package:habit_tracker/core/recurrence.dart';

// Tuesday. Monday the 21st starts this week.
final testToday = DateTime(2026, 12, 22);

ActionItem habitItem({
  String start = '2026-12-01',
  String? end,
  String? rule,
  String? time,
  int priority = defaultPriority,
  double? target,
}) => ActionItem(
  actionId: 'h',
  title: 'Read',
  kind: ActionKind.habit,
  startDate: start,
  endDate: end,
  scheduledTime: time,
  reminder: 'none',
  priority: priority,
  categoryId: 'health',
  valueType: target == null ? yesNoValueType : numericValueType,
  target: target,
  unit: target == null ? null : 'km',
  recurrenceRule: rule,
  status: activeStatus,
  updatedAt: 0,
  deletedAt: null,
);

// A new database that holds [habitItem], as every entry must belong to an item.
Future<AppDatabase> habitDatabase() async {
  final database = AppDatabase(NativeDatabase.memory());
  await database.into(database.actions).insert(habitItem());
  return database;
}

Entry entry(String date, ItemStatus status, {String? note, int? deletedAt}) =>
    Entry(
      entryId: date,
      actionId: 'h',
      date: date,
      status: status.name,
      note: note,
      updatedAt: 0,
      deletedAt: deletedAt,
    );

// A log of a habit with the given marks, read on [today].
HabitLog habitLog(
  Map<String, ItemStatus> marks, {
  String start = '2026-12-01',
  String? end,
  Recurrence? recurrence,
  DateTime? today,
}) => HabitLog(habitItem(start: start, end: end, rule: recurrence?.toRule()), [
  for (final mark in marks.entries) entry(mark.key, mark.value),
], today ?? testToday);

// A log of a numeric habit with a target of 5 km and the given numbers.
HabitLog numericLog(
  Map<String, double> amounts, {
  String start = '2026-12-19',
  Recurrence? recurrence,
}) => HabitLog(habitItem(start: start, rule: recurrence?.toRule(), target: 5), [
  for (final MapEntry(key: date, value: amount) in amounts.entries)
    entry(
      date,
      ItemStatus.forAmount(amount, 5),
    ).copyWith(amount: Value(amount), target: const Value(5)),
], testToday);

// "Some days per period": [count] days per [period].
Recurrence timesPer(int count, Period period) =>
    Recurrence(type: RepeatType.times, count: count, period: period);

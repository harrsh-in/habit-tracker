import 'package:drift/drift.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/usage_data/collection.dart';
import 'package:uuid/uuid.dart';

// Adds a new item, or updates the one with [actionId]. An update keeps the stored status.
Future<void> saveAction(
  AppDatabase database, {
  required String title,
  required ActionKind kind,
  required DateTime start,
  required int priority,
  required String categoryId,
  required Recurrence recurrence,
  String? actionId,
  DateTime? end,
  ReminderValue? reminder,
  double? target,
  String? unit,
}) async {
  final row = ActionsCompanion.insert(
    actionId: actionId ?? const Uuid().v4(),
    title: title,
    kind: kind,
    startDate: isoDate(start),
    endDate: Value(end == null ? null : isoDate(end)),
    scheduledTime: Value(reminder == null ? null : timeToDb(reminder.time)),
    reminder: (reminder?.reminder ?? Reminder.none).name,
    priority: priority,
    categoryId: categoryId,
    valueType: target == null ? yesNoValueType : numericValueType,
    target: Value(target),
    unit: Value(unit),
    recurrenceRule: Value(recurrence.toRule()),
    status: activeStatus,
    updatedAt: DateTime.now().millisecondsSinceEpoch,
  );
  if (actionId == null) {
    await database.into(database.actions).insert(row);
  } else {
    await database.transaction(() async {
      await (database.update(database.actions)
            ..where((action) => action.actionId.equals(actionId)))
          .write(row.copyWith(status: const Value.absent()));
      if (target != null) await _judgeToday(database, actionId, target);
    });
  }
  logEvent(actionId == null ? 'item_created' : 'item_edited', {
    'kind': kind.name,
    'repeat': recurrence.type.name,
    'reminder': row.reminder.value,
    'value_type': row.valueType.value,
    'priority': priority,
    'has_end': '${end != null}',
  });
}

// Checks the number of today against the new [target]. Older days keep their result (user choice), and a skipped today stays skipped.
Future<void> _judgeToday(
  AppDatabase database,
  String actionId,
  double target,
) async {
  final entry =
      await (database.select(database.entries)..where(
            (entry) =>
                entry.actionId.equals(actionId) &
                entry.date.equals(isoDate(today())),
          ))
          .getSingleOrNull();
  if (entry case Entry(:final amount?, :final status)
      when status != ItemStatus.skipped.name) {
    await saveAmount(
      database,
      actionId,
      today(),
      amount: amount,
      target: target,
    );
  }
}

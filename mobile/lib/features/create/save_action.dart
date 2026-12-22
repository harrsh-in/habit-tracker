import 'package:drift/drift.dart' show Value;
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:uuid/uuid.dart';

// Adds a new item, or updates the one with [actionId]. An update keeps the stored status.
Future<void> saveAction(
  AppDatabase database, {
  required String title,
  required ActionKind kind,
  required DateTime start,
  required int priority,
  required String category,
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
    category: category,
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
    await (database.update(database.actions)
          ..where((action) => action.actionId.equals(actionId)))
        .write(row.copyWith(status: const Value.absent()));
  }
}

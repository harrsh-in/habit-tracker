import 'package:drift/drift.dart' show Value;
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:uuid/uuid.dart';

// Adds a new item, or updates the one with [id]. An update keeps the stored status.
Future<void> saveAction(
  AppDatabase db, {
  required String title,
  required String kind,
  required DateTime start,
  required int priority,
  required String category,
  required Recurrence recurrence,
  String? id,
  DateTime? end,
  ReminderValue? reminder,
  double? target,
  String? unit,
}) async {
  final row = ActionsCompanion.insert(
    id: id ?? const Uuid().v4(),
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
  if (id == null) {
    await db.into(db.actions).insert(row);
  } else {
    await (db.update(db.actions)..where((action) => action.id.equals(id)))
        .write(row.copyWith(status: const Value.absent()));
  }
}

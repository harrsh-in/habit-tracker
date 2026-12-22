import 'package:drift/drift.dart' show Value;
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

String _date(DateTime d) => d.toIso8601String().substring(0, 10);

String _time(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

Future<void> createAction(
  AppDatabase db, {
  required String title,
  required String kind,
  required DateTime start,
  required int priority,
  required String category,
  required Recurrence recurrence,
  DateTime? end,
  ReminderValue? reminder,
  double? target,
  String unit = '',
}) async {
  await db
      .into(db.actions)
      .insert(
        ActionsCompanion.insert(
          id: const Uuid().v4(),
          title: title,
          kind: kind,
          startDate: _date(start),
          endDate: Value(end == null ? null : _date(end)),
          scheduledTime: Value(reminder == null ? null : _time(reminder.time)),
          reminder: (reminder?.reminder ?? Reminder.none).name,
          priority: priority,
          category: category,
          valueType: target == null ? 'yes_no' : 'numeric',
          target: Value(target),
          unit: Value(unit.isEmpty ? null : unit),
          recurrenceRule: Value(recurrence.toRule()),
          status: 'active',
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
}

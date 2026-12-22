import 'package:drift/drift.dart' show Value;
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:uuid/uuid.dart';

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
  String? unit,
}) async {
  await db
      .into(db.actions)
      .insert(
        ActionsCompanion.insert(
          id: const Uuid().v4(),
          title: title,
          kind: kind,
          startDate: isoDate(start),
          endDate: Value(end == null ? null : isoDate(end)),
          scheduledTime: Value(
            reminder == null ? null : timeToDb(reminder.time),
          ),
          reminder: (reminder?.reminder ?? Reminder.none).name,
          priority: priority,
          category: category,
          valueType: target == null ? 'yes_no' : 'numeric',
          target: Value(target),
          unit: Value(unit),
          recurrenceRule: Value(recurrence.toRule()),
          status: activeStatus,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
}

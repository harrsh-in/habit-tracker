import 'package:drift/drift.dart' show Value;
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/reminder.dart';

// Changes the time and reminder of an item, for every day it shows.
Future<void> setReminder(
  AppDatabase database,
  String actionId,
  ReminderValue value,
) =>
    (database.update(
      database.actions,
    )..where((action) => action.actionId.equals(actionId))).write(
      ActionsCompanion(
        scheduledTime: Value(timeToDb(value.time)),
        reminder: Value(value.reminder.name),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );

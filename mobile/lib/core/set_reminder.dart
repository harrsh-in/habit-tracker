import 'package:drift/drift.dart' show Value;
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/reminder.dart';

// Changes the time and reminder of an item, for every day it shows.
Future<void> setReminder(AppDatabase db, String id, ReminderValue value) =>
    (db.update(db.actions)..where((action) => action.id.equals(id))).write(
      ActionsCompanion(
        scheduledTime: Value(timeToDb(value.time)),
        reminder: Value(value.reminder.name),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );

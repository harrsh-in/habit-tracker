import 'package:drift/drift.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/update_action.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:uuid/uuid.dart';

// Adds a new item, or updates the one with [actionId].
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
    reminder: reminder?.reminder ?? Reminder.none,
    priority: priority,
    categoryId: categoryId,
    target: Value(target),
    unit: Value(unit),
    recurrenceRule: Value(recurrence.toRule()),
    updatedAt: timestamp(),
  );
  if (actionId == null) {
    await database.into(database.actions).insert(row);
  } else {
    await database.transaction(() async {
      await updateAction(database, actionId, row);
      if (target != null) await _judgeToday(database, actionId, target);
    });
  }
  logEvent(actionId == null ? UsageEvent.itemCreated : UsageEvent.itemEdited, {
    'kind': kind.name,
    'repeat': recurrence.type.name,
    'reminder': row.reminder.value.name,
    'value_type': target == null ? 'yes_no' : 'numeric',
    'priority': priority,
    'has_end': end != null,
    'has_time': reminder != null,
  });
}

// Checks the number of today against the new [target]. Older days keep their result (user choice), and a skipped today stays skipped.
Future<void> _judgeToday(
  AppDatabase database,
  String actionId,
  double target,
) async {
  final entry = await entryOf(database, actionId, today()).getSingleOrNull();
  if (entry case Entry(:final amount?, :final status)
      when status != ItemStatus.skipped) {
    await saveAmount(
      database,
      actionId,
      today(),
      amount: amount,
      target: target,
    );
  }
}

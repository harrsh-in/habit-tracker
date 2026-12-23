import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/limits.dart';
import 'package:habit_tracker/core/notifications/app_notification.dart';
import 'package:habit_tracker/core/notifications/notification_channel.dart';
import 'package:habit_tracker/core/notifications/open_days.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:material_ui/material_ui.dart'
    show DateUtils, DefaultMaterialLocalizations, TimeOfDay;

// Every notification after [now], soonest first, up to the limits in `limits.dart`. [logs] come in Home order, which the overview keeps.
List<AppNotification> planNotifications(
  List<HabitLog> logs,
  DateTime now, {
  TimeOfDay? overviewTime,
}) {
  final planned = <AppNotification>[];
  // Days come in order, so once the limit is reached a later day adds nothing.
  for (
    var offset = 0;
    offset < plannedDays && planned.length < maxPlannedNotifications;
    offset++
  ) {
    planned.addAll(
      _planDay(
        logs,
        DateUtils.addDaysToDate(DateUtils.dateOnly(now), offset),
        overviewTime,
      ).where((notification) => notification.time.isAfter(now)),
    );
  }
  planned.sort((first, second) => first.time.compareTo(second.time));
  return planned.take(maxPlannedNotifications).toList();
}

Iterable<AppNotification> _planDay(
  List<HabitLog> logs,
  DateTime day,
  TimeOfDay? overviewTime,
) sync* {
  if (overviewTime != null) {
    final items = [
      for (final log in logs)
        if (log.isPlannedOn(day)) log.item,
    ];
    yield AppNotification(
      channel: NotificationChannel.overview,
      day: day,
      time: _at(day, overviewTime),
      title: items.isEmpty
          ? 'Nothing planned today.'
          : 'Today: ${items.length} ${items.length == 1 ? 'item' : 'items'}',
      body: [
        for (final item in items) [?item.scheduledTime, item.title].join(' '),
      ].join('\n'),
    );
  }
  for (final log in logs) {
    final value = log.item.reminderValue;
    if (value == null || value.reminder == Reminder.none) continue;
    if (!log.isOpenOn(day)) continue;
    yield AppNotification(
      channel: NotificationChannel.values.byName(value.reminder.name),
      day: day,
      time: _at(day, value.time),
      title: log.item.title,
      // Always like "7:00 AM": a notification button plans outside the app, where the 24-hour setting of the phone is not known.
      body: const DefaultMaterialLocalizations().formatTimeOfDay(value.time),
      actionId: log.item.actionId,
      canMarkDone: log.item.target == null,
    );
  }
}

DateTime _at(DateTime day, TimeOfDay time) =>
    DateTime(day.year, day.month, day.day, time.hour, time.minute);

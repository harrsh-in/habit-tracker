import 'package:material_ui/material_ui.dart' show DateUtils, TimeOfDay;
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/open_days.dart';
import 'package:nudge/core/number_format.dart';
import 'package:nudge/core/reminder.dart';

// Every notification after [now], soonest first, up to the limits in `limits.dart`. [logs] come in Home order, which the overview keeps. From the day of [proEnd] on, its locked items get nothing.
List<AppNotification> planNotifications(
  List<HabitLog> logs,
  DateTime now, {
  TimeOfDay? overviewTime,
  ({DateTime day, Set<String> locked})? proEnd,
}) {
  final planned = <AppNotification>[];
  // Days come in order, so once the limit is reached a later day adds nothing.
  for (
    var offset = 0;
    offset < plannedDays && planned.length < maxPlannedNotifications;
    offset++
  ) {
    final day = DateUtils.addDaysToDate(DateUtils.dateOnly(now), offset);
    final dayLogs = proEnd == null || day.isBefore(proEnd.day)
        ? logs
        : [
            for (final log in logs)
              if (!proEnd.locked.contains(log.item.actionId)) log,
          ];
    planned.addAll(
      _planDay(
        dayLogs,
        day,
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
          : 'Today: ${plural(items.length, 'item')}',
      body: [
        for (final item in items) [?item.scheduledTime, item.title].join(' '),
      ].join('\n'),
    );
  }
  for (final log in logs) {
    final value = log.item.activeReminder;
    if (value == null || !log.isOpenOn(day)) continue;
    yield AppNotification(
      channel: NotificationChannel.values.byName(value.reminder.name),
      day: day,
      time: _at(day, value.time),
      title: log.item.title,
      body: notificationTime(value.time),
      actionId: log.item.actionId,
      canMarkDone: log.item.target == null,
    );
  }
}

DateTime _at(DateTime day, TimeOfDay time) =>
    DateTime(day.year, day.month, day.day, time.hour, time.minute);

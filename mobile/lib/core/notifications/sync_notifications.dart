import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/active_items.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/open_days.dart';
import 'package:nudge/core/notifications/overview_time.dart';
import 'package:nudge/core/notifications/plan_notifications.dart';
import 'package:nudge/core/notifications/schedule_notification.dart';
import 'package:nudge/core/pro/apply_item_locks.dart';
import 'package:nudge/core/pro/entitlement.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/usage_data/collection.dart';

// Makes the notifications on the phone match the database: plans the missing ones and removes the ones that no longer apply. Only the difference is sent, as Android handles them one by one.
Future<void> syncNotifications(AppDatabase database) async {
  final sinceStart = Stopwatch()..start();
  final now = clock.now();
  final day = DateUtils.dateOnly(now);
  await applyItemLocks(database);
  // The app may not run when Pro ends, so what is locked from then on is not planned past that day.
  final end = (await readPro())?.endsAt;
  final proEnd = end == null
      ? null
      : (day: end, locked: await itemsOverFreeLimit(database));
  final logs = await _readLogs(database, day);
  final overviewTime = await readOverviewTime();
  final planned = {
    for (final notification in planNotifications(
      logs,
      now,
      overviewTime: overviewTime,
      proEnd: proEnd,
    ))
      notification.notificationId: notification,
  };
  final plannedCount = planned.length;
  // What may be on screen, about to show or snoozed: the overview of today, and the reminders of yesterday and today that are not answered yet.
  final openIds = {
    if (overviewTime != null) AppNotification.notificationIdOf(null, day),
    for (final log in logs)
      if (log.item.activeReminder != null)
        for (final openDay in [DateUtils.addDaysToDate(day, -1), day])
          if (log.isOpenOn(openDay))
            AppNotification.notificationIdOf(log.item.actionId, openDay),
  };

  final plugin = FlutterLocalNotificationsPlugin();
  // Android drops the planned ones when exact alarms are turned off, but the plugin still lists them. So all are planned again.
  final canTrustList = await canPlanExact();
  for (final request in await plugin.pendingNotificationRequests()) {
    if (planned[request.id] case final wanted?) {
      if (canTrustList && wanted.toPayload() == request.payload) {
        planned.remove(request.id);
      }
      continue;
    }
    final pending = AppNotification.fromPayload(request.payload ?? '');
    // One whose time has just come is about to show, so it stays, like a snoozed one.
    final canStay = pending.isSnoozed || !pending.time.isAfter(now);
    if (!canStay || !openIds.contains(request.id)) {
      await plugin.cancel(id: request.id);
    }
  }
  for (final shown in await plugin.getActiveNotifications()) {
    final shownId = shown.id;
    if (shownId != null &&
        shown.channelId != NotificationChannel.overview.channelId &&
        !openIds.contains(shownId)) {
      await plugin.cancel(id: shownId);
    }
  }
  for (final notification in planned.values) {
    // The ones before it take time, and the plugin refuses a past time.
    if (notification.time.isAfter(clock.now())) {
      await scheduleNotification(notification);
    }
  }
  logLine('Reminders planned', {
    'count': plannedCount,
    'new_count': planned.length,
    'is_exact': canTrustList,
    'milliseconds': sinceStart.elapsedMilliseconds,
  });
}

Future<List<HabitLog>> _readLogs(AppDatabase database, DateTime day) async {
  // Yesterday counts too, as its reminder can still be on screen. An item that was over before it has nothing to remind of, so old tasks do not slow this down.
  final yesterday = isoDate(DateUtils.addDaysToDate(day, -1));
  final items =
      await (activeItems(database)..where(
            (action) =>
                (action.endDate.isNull() |
                    action.endDate.isBiggerOrEqualValue(yesterday)) &
                (action.kind.equalsValue(ActionKind.oneOff).not() |
                    action.startDate.isBiggerOrEqualValue(yesterday)),
          ))
          .get();
  final entriesOf = entriesByItem(
    await (database.select(database.entries)..where(
          (entry) => entry.date.isBiggerOrEqualValue(oldestCountedDate(day)),
        ))
        .get(),
  );
  return [
    for (final item in items)
      HabitLog(item, entriesOf[item.actionId] ?? const [], day),
  ];
}

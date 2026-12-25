import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/active_items.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/notifications/notification_access.dart';
import 'package:nudge/core/notifications/overview_time.dart';
import 'package:nudge/core/notifications/snooze_minutes.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/theme_mode.dart';
import 'package:nudge/core/usage_data/collection.dart';

// How the app is set up and how much it holds, once at each start. Only counts and fixed values. [startTime] is how long the first frame took.
Future<void> logAppState(
  ProviderContainer container, {
  required Duration startTime,
}) async {
  if (!isCollecting) return;
  final theme = container.read(themeModeProvider).name;
  final (items, account, access, overviewTime, snoozeMinutes) = await (
    activeItems(container.read(databaseProvider)).get(),
    container.read(accountProvider.future),
    container.read(notificationAccessProvider.future),
    readOverviewTime(),
    readSnoozeMinutes(),
  ).wait;
  int count(bool Function(ActionItem item) matches) =>
      items.where(matches).length;
  int countKind(ActionKind kind) => count((item) => item.kind == kind);
  int countReminder(Reminder reminder) =>
      count((item) => item.reminder == reminder.name);
  logEvent(UsageEvent.appState, {
    'habit_count': countKind(ActionKind.habit),
    'recurring_task_count': countKind(ActionKind.recurring),
    'task_count': countKind(ActionKind.oneOff),
    'numeric_count': count((item) => item.valueType == numericValueType),
    'notification_count': countReminder(Reminder.notification),
    'alarm_count': countReminder(Reminder.alarm),
    'is_logged_in': account != null,
    'has_notification_access': access.isAllowed,
    'has_overview': overviewTime != null,
    'has_haptics': container.read(hapticsProvider),
    'snooze_minutes': snoozeMinutes,
    'theme': theme,
    'start_milliseconds': startTime.inMilliseconds,
  });
}

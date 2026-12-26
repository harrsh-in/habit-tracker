import 'package:clock/clock.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/schedule_notification.dart';
import 'package:nudge/core/notifications/snooze_minutes.dart';
import 'package:nudge/core/pro/apply_item_locks.dart';
import 'package:nudge/core/usage_data/collection.dart';

// Does what the button [answer] of [notification] says. No answer changes nothing.
Future<void> answerNotification(
  AppDatabase database,
  AppNotification notification,
  String? answer,
) async {
  final actionId = notification.actionId;
  // A button of a locked item does nothing. The locks are worked out first, as the app may not have run since Pro ended.
  if (actionId == null || (await applyItemLocks(database)).contains(actionId)) {
    return;
  }
  logEvent(UsageEvent.notificationAnswered, {
    'channel': notification.channel.name,
    'answer': answer ?? 'none',
  });
  if (answer == markDoneAction) {
    await saveEntry(
      database,
      actionId,
      notification.day,
      status: ItemStatus.done,
    );
  } else if (answer == snoozeAction) {
    final wait = Duration(minutes: await readSnoozeMinutes());
    await scheduleNotification(notification.snoozedTo(clock.now().add(wait)));
  }
}

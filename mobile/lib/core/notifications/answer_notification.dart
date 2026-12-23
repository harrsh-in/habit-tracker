import 'package:clock/clock.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/notifications/app_notification.dart';
import 'package:habit_tracker/core/notifications/notification_channel.dart';
import 'package:habit_tracker/core/notifications/schedule_notification.dart';
import 'package:habit_tracker/core/notifications/snooze_minutes.dart';

// Does what the button [answer] of [notification] says. No answer changes nothing.
Future<void> answerNotification(
  AppDatabase database,
  AppNotification notification,
  String? answer,
) async {
  final actionId = notification.actionId;
  if (actionId == null) return;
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

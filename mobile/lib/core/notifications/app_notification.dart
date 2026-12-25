import 'dart:convert';

import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/notifications/notification_channel.dart';

// One notification, planned or shown. It travels as the payload, so a tap or a button gives it back whole.
class AppNotification {
  const AppNotification({
    required this.channel,
    required this.day,
    required this.time,
    required this.title,
    required this.body,
    this.actionId,
    this.canMarkDone = true,
    this.isSnoozed = false,
  });

  factory AppNotification.fromPayload(String payload) {
    final json = jsonDecode(payload) as Map<String, dynamic>;
    return AppNotification(
      channel: NotificationChannel.values.byName(json['channel'] as String),
      day: DateTime.parse(json['day'] as String),
      time: DateTime.fromMillisecondsSinceEpoch(json['time'] as int),
      title: json['title'] as String,
      body: json['body'] as String,
      actionId: json['actionId'] as String?,
      canMarkDone: json['canMarkDone'] as bool,
      isSnoozed: json['isSnoozed'] as bool,
    );
  }

  final NotificationChannel channel;
  // The day it is about. A snooze past midnight still marks this day.
  final DateTime day;
  final DateTime time;
  final String title;
  final String body;
  // The item to mark. Null for the daily overview.
  final String? actionId;
  // False for a numeric item: only its number can make a day done (user choice).
  final bool canMarkDone;
  final bool isSnoozed;

  int get notificationId => notificationIdOf(actionId, day);

  // The same number for the same item and day in every run of the app, so what was planned earlier can be found again (`hashCode` does not promise that). FNV-1a, cut to the 31 bits Android takes.
  static int notificationIdOf(String? actionId, DateTime day) =>
      '$actionId ${isoDate(day)}'.codeUnits.fold(
        0x811c9dc5,
        (hash, unit) => ((hash ^ unit) * 0x01000193) & 0xffffffff,
      ) &
      0x7fffffff;

  AppNotification snoozedTo(DateTime time) => AppNotification(
    channel: channel,
    day: day,
    time: time,
    title: title,
    body: notificationTime(TimeOfDay.fromDateTime(time)),
    actionId: actionId,
    canMarkDone: canMarkDone,
    isSnoozed: true,
  );

  String toPayload() => jsonEncode({
    'channel': channel.name,
    'day': isoDate(day),
    'time': time.millisecondsSinceEpoch,
    'title': title,
    'body': body,
    'actionId': actionId,
    'canMarkDone': canMarkDone,
    'isSnoozed': isSnoozed,
  });
}

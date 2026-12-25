import 'package:flutter/services.dart';
import 'package:nudge/core/notifications/notification_channel.dart';

// What only MainActivity.kt can do.
const phoneChannel = MethodChannel('nudge/phone');

// Opens the Android page with the sound, vibration and more of [channel].
Future<void> openChannelSettings(NotificationChannel channel) =>
    phoneChannel.invokeMethod('openChannelSettings', channel.channelId);

// Whether the user refused notifications once, so Android still shows its question one more time.
Future<bool> canAskAgain() async =>
    await phoneChannel.invokeMethod<bool>('canAskAgain') ?? false;

// What only AlarmActivity.kt can do.
const alarmChannel = MethodChannel('nudge/alarm');

// Does the same as the button [label] of the ringing notification, and closes the alarm screen.
Future<void> pressAlarmButton(String label) =>
    alarmChannel.invokeMethod('press', label);

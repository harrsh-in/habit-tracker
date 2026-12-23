import 'package:flutter/services.dart';
import 'package:habit_tracker/core/notifications/notification_channel.dart';

// What only MainActivity.kt can do.
const phoneChannel = MethodChannel('habit_tracker/phone');

// Opens the Android page with the sound, vibration and more of [channel].
Future<void> openChannelSettings(NotificationChannel channel) =>
    phoneChannel.invokeMethod('openChannelSettings', channel.id);

// Whether the user refused notifications once, so Android still shows its question one more time.
Future<bool> canAskAgain() async =>
    await phoneChannel.invokeMethod<bool>('canAskAgain') ?? false;

// The alarm is answered, so the app goes back behind the lock screen.
Future<void> closeAlarm() => phoneChannel.invokeMethod('closeAlarm');

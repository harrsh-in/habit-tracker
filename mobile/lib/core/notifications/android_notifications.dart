import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// The part of the plugin that only Android has.
AndroidFlutterLocalNotificationsPlugin? get androidNotifications =>
    FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

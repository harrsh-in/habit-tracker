import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_name.dart';
import 'package:nudge/core/app_theme.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/theme_mode.dart';
import 'package:nudge/features/alarm/alarm_screen.dart';

// All that runs in AlarmActivity.kt: one screen in the theme of the app, with no router and no database.
class AlarmApp extends ConsumerWidget {
  const AlarmApp({required this.notification, super.key});

  final AppNotification notification;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    return MaterialApp(
      title: appName,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: widgetRef.watch(themeModeProvider),
      home: AlarmScreen(notification: notification),
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_theme.dart';
import 'package:habit_tracker/core/notifications/start_notifications.dart';
import 'package:habit_tracker/core/router.dart';
import 'package:habit_tracker/core/theme_mode.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final container = ProviderContainer();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const HabitTrackerApp(),
    ),
  );
  unawaited(startNotifications(container));
}

class HabitTrackerApp extends ConsumerWidget {
  const HabitTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    return MaterialApp.router(
      title: 'Habit Tracker',
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: widgetRef.watch(themeModeProvider),
      routerConfig: widgetRef.watch(routerProvider),
    );
  }
}

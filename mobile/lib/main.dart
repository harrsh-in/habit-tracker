import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_theme.dart';
import 'package:habit_tracker/core/notifications/start_notifications.dart';
import 'package:habit_tracker/core/router.dart';
import 'package:habit_tracker/core/theme_mode.dart';
import 'package:habit_tracker/core/usage_data/consent.dart';
import 'package:habit_tracker/core/usage_data/start_usage_data.dart';
import 'package:habit_tracker/features/consent/ask_consent.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read before the first frame, so the app never flashes the wrong theme.
  final (savedMode, consent) = await (readThemeMode(), readConsent()).wait;
  final container = ProviderContainer(
    overrides: [
      themeModeProvider.overrideWith(() => ThemeModeNotifier(savedMode)),
      consentProvider.overrideWith(() => ConsentNotifier(consent)),
    ],
  );
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const HabitTrackerApp(),
    ),
  );
  unawaited(_start(container, consent));
}

// The question about usage data comes after the one about notifications, never together with it (user choice).
Future<void> _start(ProviderContainer container, Consent consent) async {
  await (startUsageData(consent), startNotifications(container)).wait;
  await askConsent(container);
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

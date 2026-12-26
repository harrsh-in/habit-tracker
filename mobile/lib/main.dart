import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_name.dart';
import 'package:nudge/core/app_theme.dart';
import 'package:nudge/core/app_update/update_checks.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/plan_in_new_time_zone.dart';
import 'package:nudge/core/notifications/start_notifications.dart';
import 'package:nudge/core/pro/store.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/sync/sync_in_background.dart';
import 'package:nudge/core/sync/sync_triggers.dart';
import 'package:nudge/core/theme_mode.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/usage_data/consent_provider.dart';
import 'package:nudge/core/usage_data/log_app_state.dart';
import 'package:nudge/core/usage_data/start_usage_data.dart';
import 'package:nudge/features/alarm/alarm_app.dart';
import 'package:nudge/features/app_update/force_update_gate.dart';
import 'package:nudge/features/consent/ask_consent.dart';
import 'package:nudge/features/download/first_download_gate.dart';
import 'package:workmanager/workmanager.dart';

Future<void> main() async {
  final sinceStart = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  // Read before the first frame, so the app never flashes the wrong theme.
  final (savedMode, consent, _) = await (
    readThemeMode(),
    readConsent(),
    loadHaptics(),
  ).wait;
  final container = ProviderContainer(
    overrides: [
      themeModeProvider.overrideWith(() => ThemeModeNotifier(savedMode)),
      consentProvider.overrideWith(() => ConsentNotifier(consent)),
    ],
  );
  runApp(
    UncontrolledProviderScope(container: container, child: const NudgeApp()),
  );
  unawaited(_start(container, sinceStart));
}

// AlarmActivity.kt starts this in place of `main`, with the payload of the notification.
@pragma('vm:entry-point')
Future<void> alarmMain(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();
  final (savedMode, _) = await (readThemeMode(), loadHaptics()).wait;
  runApp(
    ProviderScope(
      overrides: [
        themeModeProvider.overrideWith(() => ThemeModeNotifier(savedMode)),
      ],
      child: AlarmApp(
        notification: AppNotification.fromPayload(arguments.single),
      ),
    ),
  );
}

// The question about usage data comes after the one about notifications, never together with it (user choice).
Future<void> _start(ProviderContainer container, Stopwatch sinceStart) async {
  final startTime = WidgetsBinding.instance.endOfFrame.then(
    (_) => sinceStart.elapsed,
  );
  container
    ..listen(updateChecksProvider, (_, _) {})
    ..listen(syncTriggersProvider, (_, _) {})
    // Google Play can confirm a payment at any time.
    ..listen(storeProvider, (_, _) {});
  await (
    startUsageData(),
    startNotifications(container),
    HomeWidget.registerInteractivityCallback(planInNewTimeZone),
    Workmanager().initialize(syncInBackground),
  ).wait;
  await askConsent(container);
  await logAppState(container, startTime: await startTime);
}

class NudgeApp extends ConsumerWidget {
  const NudgeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    return MaterialApp.router(
      title: appName,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: widgetRef.watch(themeModeProvider),
      routerConfig: widgetRef.watch(routerProvider),
      builder: (_, child) => ForceUpdateGate(
        child: FirstDownloadGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}

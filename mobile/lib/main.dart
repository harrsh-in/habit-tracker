import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_name.dart';
import 'package:nudge/core/app_theme.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/home_widget/answer_home_widget.dart';
import 'package:nudge/core/home_widget/open_from_home_widget.dart';
import 'package:nudge/core/notifications/start_notifications.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/theme_mode.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/usage_data/start_usage_data.dart';
import 'package:nudge/features/consent/ask_consent.dart';

Future<void> main() async {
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
  unawaited(_start(container, consent));
}

// The question about usage data comes after the one about notifications, never together with it (user choice).
Future<void> _start(ProviderContainer container, Consent consent) async {
  openFromHomeWidget(container);
  await (
    startUsageData(consent),
    startNotifications(container),
    HomeWidget.registerInteractivityCallback(answerHomeWidget),
  ).wait;
  await askConsent(container);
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
    );
  }
}

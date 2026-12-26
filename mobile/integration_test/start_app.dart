import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/usage_data/consent_provider.dart';
import 'package:nudge/main.dart' as app;

// Opens the real app, with the question about usage data answered before, so it does not cover the screen.
Future<void> startApp(WidgetTester tester) async {
  final settings = ProviderContainer();
  await settings.read(consentProvider.notifier).setConsent(isGranted: false);
  settings.dispose();
  await app.main();
  await tester.pumpAndSettle();
}

// The providers of the running app.
ProviderContainer appContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(app.NudgeApp)));

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/features/settings/about_settings.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'fake_browser.dart';
import 'pump_today.dart' show tapAndSettle;

void main() {
  testWidgets('feedback opens an email with the version, or says where to', (
    tester,
  ) async {
    final browser = FakeBrowser();
    UrlLauncherPlatform.instance = browser;
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: AboutSettings())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1.2.3'), findsOneWidget);

    await tapAndSettle(tester, find.text('Send feedback'));
    expect(browser.opened, [
      'mailto:dev@harrsh.com?subject=Nudge%20-%20Habit%20Tracker%201.2.3%20feedback',
    ]);
    expect(find.byType(SnackBar), findsNothing);

    browser.canOpen = false;
    await tapAndSettle(tester, find.text('Send feedback'));
    expect(
      find.text('No email app found. Write to dev@harrsh.com.'),
      findsOneWidget,
    );
  });
}

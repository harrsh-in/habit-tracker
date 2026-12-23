import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/app_route.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/notifications/app_notification.dart';
import 'package:habit_tracker/core/notifications/notification_channel.dart';
import 'package:habit_tracker/core/router.dart';
import 'package:habit_tracker/core/usage_data/consent.dart';
import 'package:habit_tracker/features/consent/ask_consent.dart';
import 'package:habit_tracker/features/consent/consent_dialog.dart';
import 'package:habit_tracker/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'close_database.dart';
import 'habit_fixtures.dart';
import 'pump_today.dart'
    show loadDatabase, tapAndSettle, useLargeText, useTallScreen;

class _Browser extends UrlLauncherPlatform {
  final opened = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    return true;
  }
}

void main() {
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(() => closeDatabase(tester, database));
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const HabitTrackerApp(),
      ),
    );
    await loadDatabase(tester);
  }

  Future<void> ask(WidgetTester tester) async {
    unawaited(askConsent(container));
    await tester.pumpAndSettle();
  }

  for (final (name, answer, consent) in [
    (
      'Allow',
      (WidgetTester tester) => tester.tap(find.text('Allow')),
      Consent.granted,
    ),
    (
      'No thanks',
      (WidgetTester tester) => tester.tap(find.text('No thanks')),
      Consent.denied,
    ),
    (
      'the back button',
      (WidgetTester tester) => tester.binding.handlePopRoute(),
      Consent.denied,
    ),
    (
      'a tap outside',
      (WidgetTester tester) => tester.tapAt(const Offset(5, 5)),
      Consent.denied,
    ),
  ]) {
    testWidgets('$name answers for good', (tester) async {
      await start(tester);
      await ask(tester);
      expect(find.byType(ConsentDialog), findsOneWidget);

      await answer(tester);
      await tester.pumpAndSettle();
      expect(container.read(consentProvider), consent);
      expect(await readConsent(), consent);

      await ask(tester);
      expect(find.byType(ConsentDialog), findsNothing);
    });
  }

  testWidgets('both answers look the same', (tester) async {
    await start(tester);
    await ask(tester);

    final [no, yes] = [
      for (final label in ['No thanks', 'Allow'])
        find.widgetWithText(TextButton, label),
    ];
    expect(tester.getSize(no), tester.getSize(yes));
    Color? color(Finder button) =>
        tester.widget<TextButton>(button).style?.foregroundColor?.resolve({});
    expect(color(no), color(yes));
  });

  testWidgets('it does not cover an alarm', (tester) async {
    await start(tester);
    unawaited(
      container
          .read(routerProvider)
          .pushNamed(
            AppRoute.alarm.name,
            extra: AppNotification(
              channel: NotificationChannel.alarm,
              day: testToday,
              time: testToday,
              title: 'Read',
              body: '',
              actionId: 'h',
            ),
          ),
    );
    await tester.pumpAndSettle();
    await ask(tester);

    expect(find.byType(ConsentDialog), findsNothing);
    expect(container.read(consentProvider), Consent.notAsked);
  });

  testWidgets('it fits a small phone with large text', (tester) async {
    useLargeText(tester);
    await start(tester);
    await ask(tester);

    await tapAndSettle(tester, find.text('No thanks'));
    expect(container.read(consentProvider), Consent.denied);
  });

  testWidgets(
    'the prompt and Settings open the policy, and Settings changes the answer',
    (tester) async {
      final browser = _Browser();
      UrlLauncherPlatform.instance = browser;
      useTallScreen(tester);
      await start(tester);
      await ask(tester);
      await tapAndSettle(tester, find.text('Privacy policy'));
      await tapAndSettle(tester, find.text('Allow'));

      await tapAndSettle(tester, find.text('Settings'));
      final toggle = find.text('Share usage & crash data');
      await tapAndSettle(tester, find.text('Privacy policy'));
      expect(browser.opened, [
        for (var taps = 0; taps < 2; taps++)
          'https://harrsh-in.github.io/habit-tracker/privacy-policy.html',
      ]);

      for (final consent in [Consent.denied, Consent.granted]) {
        await tapAndSettle(tester, toggle);
        expect(container.read(consentProvider), consent);
        expect(await readConsent(), consent);
      }
    },
  );
}

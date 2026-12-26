import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/date_picker/month_grid.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/privacy_policy.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/tab_pages.dart';
import 'package:nudge/features/consent/consent_dialog.dart';
import 'package:nudge/features/plans/plans_screen.dart';
import 'package:nudge/features/today/date_strip.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'fake_browser.dart';
import 'fake_phone.dart';
import 'fake_posthog.dart';
import 'fake_server.dart';
import 'fake_store.dart';
import 'pump_account.dart';
import 'pump_today.dart';

void main() {
  late FakePostHog postHog;
  setUp(() async {
    postHog = FakePostHog();
    await setCollecting(isOn: true);
  });

  // Without the open screen, which PostHog adds.
  List<Object?> events(String name) => [
    for (final (event, properties) in postHog.events)
      if (event == name) {...properties}..remove(r'$screen_name'),
  ];

  testWidgets('it logs the tab a habit opens on and each tab after it', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.stats);
    await tapAndSettle(tester, find.text('Calendar'));

    expect(events('habit_tab_opened'), [
      {'tab': 'stats'},
      {'tab': 'calendar'},
    ]);
  });

  testWidgets('it logs a move to another month on Today and in Calendar', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    for (final arrow in ['Previous month', 'Next month', 'Next month']) {
      await tapAndSettle(tester, find.byTooltip(arrow));
    }
    await tapAndSettle(tester, find.byTooltip('Previous month'));
    await openHabitFromSheet(tester, HabitTab.calendar);
    await tapAndSettle(tester, find.byTooltip('Previous month'));

    expect(events('month_changed'), [
      for (final time in ['past', 'current', 'future', 'current', 'past'])
        {'period': 'month', 'time': time},
    ]);
  });

  testWidgets('it logs a new item that is given up, not one that is saved', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    Future<void> open() async {
      await tapAndSettle(tester, find.byType(FloatingActionButton));
      await tapAndSettle(tester, find.text('Habit').last);
    }

    await open();
    await tapAndSettle(tester, find.byType(CloseButton));
    await open();
    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();
    await tapAndSettle(tester, find.byType(CloseButton));
    await tapAndSettle(tester, find.text('Discard'));
    expect(events('form_abandoned'), [
      for (final hasChanges in [false, true])
        {'kind': 'habit', 'has_changes': hasChanges},
    ]);

    postHog.events.clear();
    await open();
    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();
    await tapAndLoad(tester, find.text('Save'));
    expect(events('item_created'), hasLength(1));
    expect(events('form_abandoned'), isEmpty);
  });

  testWidgets('it logs the day that is chosen, and where', (tester) async {
    useTallScreen(tester);
    await pumpToday(tester);
    await loadDatabase(tester);
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byType(DateStrip),
        matching: find.text('${today().day}'),
      ),
    );
    await tapAndSettle(tester, find.byTooltip('Pick date'));
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byType(MonthGrid),
        matching: find.text('${today().day}'),
      ),
    );

    expect(events('day_selected'), [
      for (final source in ['strip', 'picker'])
        {'time': 'current', 'source': source},
    ]);
  });

  testWidgets('it logs the sheets, and the advanced options once shown', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await tapAndSettle(tester, find.text('Test 1'));
    await tapAndLoad(tester, find.text('Activity'));
    for (var sheet = 0; sheet < 2; sheet++) {
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
    }
    await tapAndSettle(tester, find.byType(FloatingActionButton));
    await tapAndSettle(tester, find.text('Habit').last);
    for (var taps = 0; taps < 2; taps++) {
      await tapAndSettle(tester, find.text('Advanced options'));
    }

    expect(events('entry_sheet_opened'), [
      {'kind': 'habit', 'time': 'current'},
    ]);
    expect(events('activity_sheet_opened'), [
      {'kind': 'habit'},
    ]);
    expect(events('add_sheet_opened'), hasLength(1));
    expect(events('advanced_options_opened'), hasLength(1));
  });

  testWidgets('it logs a tab of Plans by tap and by swipe', (tester) async {
    await pumpToday(tester, home: const Scaffold(body: PlansScreen()));
    await loadDatabase(tester);
    await tapAndSettle(tester, find.text('Recurring tasks'));
    for (final toLeft in [true, true, false]) {
      await swipeAndSettle(tester, find.byType(TabPages), toLeft: toLeft);
    }

    expect(events('plans_tab_opened'), [
      for (final kind in ['recurring', 'oneOff', 'recurring']) {'kind': kind},
    ]);
  });

  testWidgets('it logs month or year in Statistics', (tester) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.stats);
    await loadDatabase(tester);
    await tapAndSettle(tester, find.text('Year'));

    expect(events('stats_period_changed'), [
      {'period': 'year'},
    ]);
  });

  testWidgets('it logs the permission and the Android page of a reminder', (
    tester,
  ) async {
    fakePhone.isAllowed = false;
    await pumpAccount(tester);
    for (var taps = 0; taps < 2; taps++) {
      await tapSetting(tester, 'Alarm Reminders');
    }

    expect(events('notification_permission_answered'), [
      {'is_allowed': true},
    ]);
    expect(events('channel_settings_opened'), [
      {'channel': 'alarm'},
    ]);
  });

  testWidgets('it logs what happens to the data of the phone at a login', (
    tester,
  ) async {
    await pumpAccount(tester);
    await addHabit(tester);
    fakeServer.answers['/sign-in/email'] = loggedInAnswer;
    await openLogIn(tester);
    for (final tapAnswer in [
      () => tester.tapAt(const Offset(5, 5)),
      () => tester.tap(find.text('Add to account')),
    ]) {
      await submitAndWait(tester);
      await tapAnswer();
      await loadDatabase(tester);
    }

    expect(events('phone_data_answered'), [
      for (final choice in ['closed', 'add']) {'choice': choice},
    ]);
  });

  testWidgets('it logs whether a leaked password is kept', (tester) async {
    await pumpAccount(tester);
    await fillSignUp(tester);
    fakeServer.refusesLeaked = true;
    await submit(tester);
    await tapAndSettle(tester, find.text('Choose another'));
    await submitLeaked(tester);

    expect(events('leaked_password_answered'), [
      for (final isKept in [false, true]) {'is_kept': isKept},
    ]);
  });

  testWidgets('it logs each request and sync, and why one failed', (
    tester,
  ) async {
    final container = await pumpAccount(tester, isLoggedIn: true);
    await syncNow(tester, container);
    fakeServer.isReachable = false;
    await syncNow(tester, container);

    final milliseconds = isA<int>();
    final failure = {'reason': 'offline', 'milliseconds': milliseconds};
    expect(
      [
        for (final log in postHog.logs)
          [log['body'], log['level'], log['attributes']],
      ],
      [
        for (final path in ['/sync/pull', '/sync/push'])
          [
            'Request finished',
            'info',
            {'path': path, 'status': 200, 'milliseconds': milliseconds},
          ],
        [
          'Sync finished',
          'info',
          {'received_count': 0, 'sent_count': 14, 'milliseconds': milliseconds},
        ],
        [
          'Request finished',
          'warn',
          {'path': '/sync/pull', ...failure},
        ],
        ['Sync failed', 'warn', failure],
      ],
    );
  });

  testWidgets('it logs once why the security check did not load', (
    tester,
  ) async {
    await pumpAccount(tester);
    fakeWebView.answer = null;
    await tapSetting(tester, 'Log in');
    for (var errors = 0; errors < 2; errors++) {
      fakeWebView.send('{"error":"110200"}');
    }
    await tester.pumpAndSettle();

    final log = postHog.logs.single;
    expect(log['body'], 'Security check failed');
    expect(log['attributes'], {'reason': 'check_error'});
  });

  testWidgets('it logs the paywall and each step of a purchase', (
    tester,
  ) async {
    useTallScreen(tester);
    fakePhone.stored.remove('entitlement');
    final container = await pumpAccount(tester, isLoggedIn: true);
    fakeServer.answers[planPath] = planAnswer(null);
    fakeServer.answers['/purchases'] = planAnswer(null);
    container.read(routerProvider).pushNamed(AppRoute.paywall.name).ignore();
    await loadDatabase(tester);
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await loadDatabase(tester);
    }

    Future<void> send(PurchaseDetails purchase) async {
      fakePhone.store.send([purchase]);
      await loadDatabase(tester);
    }

    await tap('Continue');
    await send(playPurchase(state: PurchaseStateWrapper.pending));
    await send(playPurchase()..status = PurchaseStatus.error);
    fakePhone.store.owned = [playPurchase(isAcknowledged: true)];
    await tap('Restore purchases');
    await send(playPurchase());

    expect(
      [
        for (final (event, properties) in postHog.events)
          if (event.startsWith('paywall') || event.startsWith('purchase'))
            (event, {...properties}..remove(r'$screen_name')),
      ].map((event) => '${event.$1} ${event.$2}'),
      [
        'paywall_opened {}',
        'purchase_started {plan: yearly}',
        'purchase_pending {product: pro}',
        'purchase_failed {}',
        'purchase_restored {}',
        'purchase_done {product: pro}',
      ],
    );
  });

  testWidgets('it logs that the policy was opened', (tester) async {
    useTallScreen(tester);
    UrlLauncherPlatform.instance = FakeBrowser();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ConsentDialog())),
    );
    await tapAndSettle(tester, find.text(privacyPolicyLabel));

    expect(events('privacy_policy_opened'), hasLength(1));
  });
}

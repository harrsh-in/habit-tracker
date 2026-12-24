import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/privacy_policy.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/consent/consent_dialog.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'fake_browser.dart';
import 'fake_firebase.dart';
import 'pump_today.dart';

List<Object?> _events(String name) => [
  for (final (event, parameters) in fakeFirebase.events)
    if (event == name) parameters,
];

void main() {
  setUp(() async {
    await Firebase.initializeApp();
    await setCollecting(isOn: true);
  });

  testWidgets('it logs the tab a habit opens on and each tab after it', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.stats);
    await tapAndSettle(tester, find.text('Calendar'));

    expect(_events('habit_tab_opened'), [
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

    expect(_events('month_changed'), [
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
    expect(_events('form_abandoned'), [
      for (final hasChanges in [false, true])
        {'kind': 'habit', 'has_changes': '$hasChanges'},
    ]);

    fakeFirebase.events.clear();
    await open();
    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();
    await tapAndLoad(tester, find.text('Save'));
    expect(_events('item_created'), hasLength(1));
    expect(_events('form_abandoned'), isEmpty);
  });

  testWidgets('it logs that the policy was opened', (tester) async {
    UrlLauncherPlatform.instance = FakeBrowser();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ConsentDialog())),
    );
    await tapAndSettle(tester, find.text(privacyPolicyLabel));

    expect(_events('privacy_policy_opened'), hasLength(1));
  });
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/widgets/add_button.dart';
import 'package:nudge/features/create/create_screen.dart';
import 'package:nudge/features/paywall/paywall_screen.dart';

import 'fake_phone.dart';
import 'pump_today.dart';

void main() {
  // Today with one single task, which is Done when [isDone], and [habits] habits. A Free user unless [isPro].
  Future<void> pumpItems(
    WidgetTester tester, {
    required int habits,
    bool isDone = false,
    bool isPro = false,
  }) async {
    if (!isPro) fakePhone.stored.remove('entitlement');
    await pumpToday(tester, routed: true);
    await addItem(tester, title: 'Bill', kind: ActionKind.oneOff);
    if (isDone) await markItem(tester, status: ItemStatus.done);
    for (var index = 0; index < habits; index++) {
      await addItem(tester, title: 'Habit $index');
    }
  }

  for (final (name, habits, isDone, isPro, screen) in [
    ('below the limit', 3, false, false, CreateScreen),
    ('at the limit', 4, false, false, PaywallScreen),
    ('at the limit with a finished task', 4, true, false, CreateScreen),
    ('full beside a finished task', 5, true, false, PaywallScreen),
    ('with Pro', 6, false, true, CreateScreen),
  ]) {
    testWidgets('a new item $name opens $screen', (tester) async {
      await pumpItems(tester, habits: habits, isDone: isDone, isPro: isPro);
      await tapAndSettle(tester, find.byType(AddButton));
      // The one of the add sheet, over the chips of the items.
      await tapAndSettle(tester, find.text('Habit').last);
      await loadDatabase(tester);
      expect(find.byType(screen), findsOneWidget);
    });
  }

  // The other two ways to a new item, both on Plans.
  testWidgets('the add button and the empty list of Plans keep the limit', (
    tester,
  ) async {
    fakePhone.stored['entitlement'] = jsonEncode(monthlyPro(DateTime(2000)));
    final container = await pumpToday(tester, routed: true);
    for (var index = 0; index < 5; index++) {
      await addItem(tester, title: 'Habit $index');
    }
    container.read(routerProvider).goNamed(AppRoute.plans.name);
    await loadDatabase(tester);

    Future<void> expectPaywall(Finder way) async {
      await tapAndSettle(tester, way);
      await loadDatabase(tester);
      expect(find.byType(PaywallScreen), findsOneWidget);
      await tapAndSettle(tester, find.byType(CloseButton));
    }

    await expectPaywall(find.byType(AddButton));
    await tapAndSettle(tester, find.text('Recurring tasks'));
    await loadDatabase(tester);
    await expectPaywall(find.text('Add'));
  });
}

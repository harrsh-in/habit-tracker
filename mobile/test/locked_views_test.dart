import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/pro/apply_item_locks.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/features/habit/score_card.dart';
import 'package:nudge/features/paywall/paywall_screen.dart';
import 'package:nudge/features/plans/habit_card.dart';
import 'package:nudge/features/plans/locked_card.dart';

import 'fake_phone.dart';
import 'pump_today.dart';

const _calendarReason = 'The calendar needs Nudge Pro.';
const _yearReason = 'The Year view needs Nudge Pro.';

void main() {
  void setPro(bool isPro) {
    if (!isPro) fakePhone.stored.remove('entitlement');
  }

  // Plans with five habits and one recurring task, which is over the free limit, as it has the lowest priority.
  Future<void> pumpPlans(WidgetTester tester, {required bool isPro}) async {
    setPro(isPro);
    useTallScreen(tester);
    final container = await pumpToday(tester, routed: true);
    for (var index = 0; index < 5; index++) {
      await addItem(tester, title: 'Habit $index', priority: 1);
    }
    await addItem(tester, title: 'Water plants', kind: ActionKind.recurring);
    await tester.runAsync(() => applyItemLocks(testDatabase));
    container.read(routerProvider).goNamed(AppRoute.plans.name);
    await loadDatabase(tester);
    await tapAndSettle(tester, find.text('Recurring tasks'));
    await loadDatabase(tester);
  }

  testWidgets('a locked item of Plans shows its title and a lock', (
    tester,
  ) async {
    await pumpPlans(tester, isPro: false);
    expect(find.byType(LockedCard), findsOneWidget);
    expect(find.text('Water plants'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.byType(HabitCard), findsNothing);
    expect(find.textContaining('No recurring tasks'), findsNothing);

    await tapAndSettle(tester, find.byType(LockedCard));
    await loadDatabase(tester);
    expect(find.byType(PaywallScreen), findsOneWidget);
  });

  testWidgets('a locked item can be deleted', (tester) async {
    await pumpPlans(tester, isPro: false);
    await tapAndSettle(tester, find.byTooltip('Delete'));
    await tapAndLoad(tester, find.text('Delete'));
    expect(find.byType(LockedCard), findsNothing);
    expect(find.text('No recurring tasks yet.'), findsOneWidget);
  });

  testWidgets('with Pro nothing on Plans is locked', (tester) async {
    await pumpPlans(tester, isPro: true);
    expect(find.byType(LockedCard), findsNothing);
    expect(find.byType(HabitCard), findsOneWidget);
  });

  testWidgets('the locked views fit large text on a phone held sideways', (
    tester,
  ) async {
    setPro(false);
    await pumpToday(tester, routed: true);
    await addItem(tester);
    await openHabitFromSheet(tester, HabitTab.calendar);
    await loadDatabase(tester);
    useLargeText(tester, size: sidewaysPhone);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final isPro in [false, true]) {
    final name = isPro ? 'Pro' : 'a Free user';
    final locked = isPro ? findsNothing : findsOneWidget;

    testWidgets('the Calendar tab for $name', (tester) async {
      setPro(isPro);
      await pumpToday(tester, routed: true);
      await addItem(tester);
      await openHabitFromSheet(tester, HabitTab.calendar);
      await loadDatabase(tester);
      expect(find.text(_calendarReason), locked);
      expect(find.byTooltip('Next month'), isPro ? findsWidgets : findsNothing);
      if (isPro) return;

      await tapAndSettle(tester, find.text('See Nudge Pro'));
      await loadDatabase(tester);
      expect(find.byType(PaywallScreen), findsOneWidget);
    });

    testWidgets('the Year view for $name, and the free Month view', (
      tester,
    ) async {
      setPro(isPro);
      await pumpToday(tester, routed: true);
      await addItem(tester);
      await openHabitFromSheet(tester, HabitTab.stats);
      await loadDatabase(tester);
      expect(find.byType(ScoreCard), findsOneWidget);
      expect(find.text(_yearReason), findsNothing);

      await tapAndSettle(tester, find.text('Year'));
      expect(find.text(_yearReason), locked);
      expect(find.byType(ScoreCard), isPro ? findsOneWidget : findsNothing);

      // The bar stays, so the Month view is one tap away.
      await tapAndSettle(tester, find.text('Month'));
      expect(find.byType(ScoreCard), findsOneWidget);
    });
  }
}

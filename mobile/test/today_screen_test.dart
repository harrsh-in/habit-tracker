import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/date_picker/month_grid.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:habit_tracker/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

Future<ProviderContainer> _pumpToday(WidgetTester tester) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: TodayScreen()),
    ),
  );
  return container;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openSheet(WidgetTester tester) =>
    _tap(tester, find.byTooltip('Pick date'));

double _middle(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio / 2;

void main() {
  final now = today();
  final tomorrow = now.add(const Duration(days: 1));
  final grid = find.byType(MonthGrid);

  testWidgets('strip opens centred on today, also after a far jump', (
    tester,
  ) async {
    final container = await _pumpToday(tester);
    expect(find.text('Today'), findsOneWidget);
    expect(
      tester.getCenter(find.text('${now.day}')).dx,
      closeTo(_middle(tester), 1),
    );

    container
        .read(selectedDateProvider.notifier)
        .select(DateTime(now.year + 10, 6, 15));
    await tester.pumpAndSettle();
    expect(find.text('Jun 15, ${now.year + 10}'), findsOneWidget);
    expect(tester.getCenter(find.text('15')).dx, closeTo(_middle(tester), 1));
  });

  test('selecting a date outside the range clamps it', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(selectedDateProvider.notifier);
    notifier.select(DateTime(1999));
    expect(container.read(selectedDateProvider), calendarStart);
    notifier.select(DateTime(3000));
    expect(container.read(selectedDateProvider), calendarEnd);
  });

  testWidgets('tapping a day in the strip selects it', (tester) async {
    await _pumpToday(tester);
    await _tap(tester, find.text('${tomorrow.day}'));
    expect(find.text('Today'), findsNothing);
    expect(find.text(dateTitle(tomorrow)), findsOneWidget);
  });

  testWidgets('sheet: CLOSE keeps the date, TODAY goes back to today', (
    tester,
  ) async {
    final container = await _pumpToday(tester);
    container.read(selectedDateProvider.notifier).select(tomorrow);
    await tester.pumpAndSettle();

    await _openSheet(tester);
    await _tap(tester, find.text('CLOSE'));
    expect(grid, findsNothing);
    expect(find.text(dateTitle(tomorrow)), findsOneWidget);

    await _openSheet(tester);
    await _tap(tester, find.text('TODAY'));
    expect(grid, findsNothing);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('sheet: pick a year, a month, then a day, and it closes', (
    tester,
  ) async {
    await _pumpToday(tester);
    await _openSheet(tester);
    await _tap(tester, find.text('${now.year}'));
    await _tap(tester, find.text('${now.year + 1}'));
    await _tap(tester, find.text(abbreviate(monthNames[now.month - 1])));
    // First "1" is the 1st of the month; the next month's 1st comes after it.
    await _tap(
      tester,
      find.descendant(of: grid, matching: find.text('1')).first,
    );
    expect(grid, findsNothing);
    expect(
      find.text(dateTitle(DateTime(now.year + 1, now.month))),
      findsOneWidget,
    );
  });
}

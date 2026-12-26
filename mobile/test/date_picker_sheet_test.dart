import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/date_picker/date_picker_sheet.dart';
import 'package:nudge/core/date_picker/month_grid.dart';
import 'package:nudge/core/date_picker/month_of_year_grid.dart';
import 'package:nudge/core/date_picker/year_grid.dart';
import 'package:nudge/core/dates.dart';

import 'pump_today.dart'
    show inside, sidewaysPhone, swipeAndSettle, tapAndSettle, useLargeText;

// Years are relative to today, so the tests stay valid as the range rolls.
final _year = today().year;

// Opens the sheet from a button. [result] gets what the sheet returns.
Future<void> _open(
  WidgetTester tester,
  ValueSetter<DateTime?> result, {
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result(
            await showDatePickerSheet(
              context,
              initial: DateTime(_year + 1, 6, 15),
              firstDate: firstDate,
              lastDate: lastDate,
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    ),
  );
  await tapAndSettle(tester, find.text('Open'));
}

Finder _day(String text) =>
    find.descendant(of: find.byType(MonthGrid), matching: find.text(text));

void main() {
  testWidgets('the arrows move one month back and forward', (tester) async {
    await _open(tester, (_) {});
    expect(find.text(monthNames[5]), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Next month'));
    expect(find.text(monthNames[6]), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Previous month'));
    await tapAndSettle(tester, find.byTooltip('Previous month'));
    expect(find.text(monthNames[4]), findsOneWidget);
  });

  testWidgets('a swipe moves a month over the days, a year over the months', (
    tester,
  ) async {
    await _open(tester, (_) {}, lastDate: DateTime(_year + 2, 7, 20));
    await swipeAndSettle(tester, find.byType(MonthGrid), toLeft: true);
    expect(find.text(monthNames[6]), findsOneWidget);
    // The header takes the swipe too.
    await swipeAndSettle(tester, find.text(monthNames[6]), toLeft: false);
    expect(find.text(monthNames[5]), findsOneWidget);

    await tapAndSettle(tester, find.text(monthNames[5]));
    // There is no second year after this one, so the last swipe does nothing.
    for (var swipes = 0; swipes < 2; swipes++) {
      await swipeAndSettle(tester, find.byType(MonthOfYearGrid), toLeft: true);
      expect(find.text('${_year + 2}'), findsOneWidget);
    }
  });

  testWidgets('days before firstDate cannot be picked', (tester) async {
    DateTime? picked;
    await _open(
      tester,
      (date) => picked = date,
      firstDate: DateTime(_year + 1, 6, 10),
    );

    // June 5 comes before the first date: the sheet stays open.
    await tapAndSettle(tester, _day('5').first);
    expect(find.byType(MonthGrid), findsOneWidget);

    await tapAndSettle(tester, _day('20'));
    expect(find.byType(MonthGrid), findsNothing);
    expect(picked, DateTime(_year + 1, 6, 20));
  });

  testWidgets('TODAY is off when today is outside the range', (tester) async {
    await _open(tester, (_) {}, firstDate: DateTime(_year + 1, 6, 10));
    final today = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'TODAY'),
    );
    expect(today.onPressed, isNull);
  });

  testWidgets('picking a year moves to the nearest month in range', (
    tester,
  ) async {
    await _open(
      tester,
      (_) {},
      firstDate: DateTime(_year + 1, 6, 10),
      lastDate: DateTime(_year + 3, 3, 20),
    );
    await tapAndSettle(tester, find.text('${_year + 1}'));
    // Picking a year opens the month selector for that year.
    await tapAndSettle(tester, find.text('${_year + 3}'));
    expect(find.byType(MonthOfYearGrid), findsOneWidget);
    // June is after the last date, so the sheet moved to March.
    expect(find.text('March'), findsOneWidget);
    await tapAndSettle(tester, find.text('Jun'));
    expect(find.byType(MonthOfYearGrid), findsOneWidget);

    await tapAndSettle(tester, find.text('Mar'));
    expect(find.byType(MonthGrid), findsOneWidget);
    final next = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_right),
    );
    expect(next.onPressed, isNull);
  });

  testWidgets('the years open within their list, near the end too', (
    tester,
  ) async {
    await _open(tester, (_) {}, lastDate: DateTime(_year + 1, 6, 20));
    await tester.tap(find.text('${_year + 1}'));
    await tester.pump();

    final years = tester
        .state<ScrollableState>(inside(YearGrid, find.byType(Scrollable)))
        .position;
    expect(years.outOfRange, isFalse);
    expect(inside(YearGrid, find.text('${_year + 1}')), findsOneWidget);
  });

  testWidgets('tapping the month opens the months of the same year', (
    tester,
  ) async {
    await _open(tester, (_) {});
    await tapAndSettle(tester, find.text('June'));
    expect(find.byType(MonthOfYearGrid), findsOneWidget);

    await tapAndSettle(tester, find.text('Mar'));
    expect(find.byType(MonthGrid), findsOneWidget);
    expect(find.text('March'), findsOneWidget);
    expect(find.text('${_year + 1}'), findsOneWidget);
  });

  testWidgets('over the months the arrows change the year, within the range', (
    tester,
  ) async {
    await _open(
      tester,
      (_) {},
      firstDate: DateTime(_year + 1, 6, 10),
      lastDate: DateTime(_year + 2, 3, 20),
    );
    await tapAndSettle(tester, find.text('June'));
    bool isEnabled(IconData arrow) =>
        tester
            .widget<IconButton>(find.widgetWithIcon(IconButton, arrow))
            .onPressed !=
        null;
    expect(isEnabled(Icons.chevron_left), isFalse);

    // June is after the last date, so the next year opens on March.
    await tapAndSettle(tester, find.byTooltip('Next year'));
    expect(find.byType(MonthOfYearGrid), findsOneWidget);
    expect(find.text('March'), findsOneWidget);
    expect(find.text('${_year + 2}'), findsOneWidget);
    expect(isEnabled(Icons.chevron_right), isFalse);

    await tapAndSettle(tester, find.text('${_year + 2}'));
    expect(isEnabled(Icons.chevron_left), isFalse);
  });

  testWidgets('months before firstDate cannot be picked', (tester) async {
    await _open(tester, (_) {}, firstDate: DateTime(_year + 1, 6, 10));
    await tapAndSettle(tester, find.text('June'));

    await tapAndSettle(tester, find.text('Jan'));
    expect(find.byType(MonthOfYearGrid), findsOneWidget);

    await tapAndSettle(tester, find.text('Jun'));
    expect(find.byType(MonthGrid), findsOneWidget);
  });

  testWidgets('CLOSE returns nothing, also on a phone held sideways', (
    tester,
  ) async {
    useLargeText(tester, size: sidewaysPhone);
    DateTime? picked = DateTime(2000);
    await _open(tester, (date) => picked = date);
    await tapAndSettle(tester, find.text('CLOSE'));
    expect(picked, isNull);
  });
}

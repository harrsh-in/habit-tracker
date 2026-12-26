import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/features/today/mark_button.dart';

import 'pump_today.dart';

final _button = find.byType(MarkButton);

void main() {
  testWidgets('a tap marks an item done, the next one pending', (tester) async {
    await pumpToday(tester);
    await addItem(tester);
    for (final (icon, line) in [
      (Icons.check, 'All done for today'),
      (Icons.schedule, '0 of 1 done'),
    ]) {
      await tapAndLoad(tester, _button);
      expect(find.byIcon(icon), findsOneWidget);
      expect(find.text(line), findsOneWidget);
      expect(find.textContaining('Reminders'), findsNothing);
    }
  });

  testWidgets('a past day counts its items, with no line for today', (
    tester,
  ) async {
    final container = await pumpToday(tester);
    final yesterday = DateUtils.addDaysToDate(today(), -1);
    await addItem(tester, start: yesterday);
    await selectDay(tester, container, yesterday);
    await tapAndLoad(tester, _button);
    expect(find.text('1 of 1 done'), findsOneWidget);
  });

  testWidgets('a numeric item asks for its number', (tester) async {
    await pumpToday(tester);
    await addItem(tester, target: 5);
    await tapAndSettle(tester, _button);
    await type(tester, find.byType(TextField), '5');
    await tapAndLoad(tester, find.text('Save'));
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('on a day ahead a tap opens the sheet', (tester) async {
    final container = await pumpToday(tester);
    await addItem(tester);
    await selectDay(tester, container, DateUtils.addDaysToDate(today(), 1));
    await tapAndSettle(tester, _button);
    expect(find.textContaining('Reminders'), findsOneWidget);
  });

  testWidgets('a mark that cannot be saved says so', (tester) async {
    await pumpToday(tester);
    await addItem(tester);
    await failWrites(tester, 'INSERT', 'entries');
    await tapAndLoad(tester, _button);
    expect(find.text(saveFailedMessage), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);
  });
}

import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/features/today/entry_sheet.dart';
import 'package:nudge/features/today/selected_date.dart';
import 'package:nudge/features/today/sheet_icon_bar.dart';

import 'pump_today.dart';

Future<void> _openSheet(WidgetTester tester) =>
    tapAndSettle(tester, find.text('Test 1'));

final _dialogField = find.descendant(
  of: find.byType(Dialog),
  matching: find.byType(TextField),
);

void main() {
  testWidgets(
    'Done, Fail, Skip and Pending change the row and close the sheet',
    (tester) async {
      await pumpToday(tester);
      await addItem(tester);
      await _openSheet(tester);
      for (final label in ['Reminders for all days', 'Add note ...', 'Skip']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Reset entry'), findsNothing);

      for (final (action, icon) in [
        ('Done', Icons.check),
        ('Fail', Icons.close),
        ('Skip', Icons.remove),
        ('Pending', Icons.schedule),
      ]) {
        await tapAndLoad(tester, find.text(action));
        expect(find.textContaining('Reminders'), findsNothing);
        expect(find.byIcon(icon), findsOneWidget);
        await _openSheet(tester);
      }

      await tapAndLoad(tester, find.text('Skip'));
      await _openSheet(tester);
      expect(
        tester.widget<Text>(find.text('Skip')).style!.color,
        AppColors.light.skipped,
      );
    },
  );

  testWidgets('a status that cannot be saved says so', (tester) async {
    await pumpToday(tester);
    await addItem(tester);
    await failWrites(tester, 'INSERT', 'entries');
    await _openSheet(tester);

    await tapAndLoad(tester, find.text('Done'));
    expect(find.text(saveFailedMessage), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNothing);
  });

  testWidgets('a second tap during a slow save closes only the sheet', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester);
    for (final action in ['Done', 'Skip']) {
      await _openSheet(tester);
      // Other writes wait until this transaction ends.
      final slowWrite = Completer<void>();
      unawaited(testDatabase.transaction(() => slowWrite.future));
      await tester.tap(find.text(action));
      await tester.tap(find.text(action), warnIfMissed: false);
      slowWrite.complete();
      await loadDatabase(tester);
      expect(find.textContaining('Reminders'), findsNothing, reason: action);
      expect(find.text('Test 1'), findsOneWidget, reason: action);
    }
  });

  testWidgets('the sheet closes when the day moves on at midnight', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester);
    for (final openRow in [null, 'Add note ...', 'Activity']) {
      await _openSheet(tester);
      if (openRow != null) await tapAndSettle(tester, find.text(openRow));
      await tester.pump(
        DateUtils.addDaysToDate(today(), 1).difference(clock.now()),
      );
      await loadDatabase(tester);
      expect(find.byType(Dialog), findsNothing);
      expect(find.textContaining('Reminders'), findsNothing);
      expect(find.text('Test 1'), findsOneWidget);
    }
  });

  testWidgets('a note is added, kept, cleared or cancelled', (tester) async {
    await pumpToday(tester);
    await addItem(tester);
    await _openSheet(tester);

    await tapAndSettle(tester, find.text('Add note ...'));
    await tester.enterText(_dialogField, ' felt good ');
    await tapAndLoad(tester, find.text('Save'));
    expect(find.text('felt good'), findsOneWidget);
    expect(find.textContaining('Reminders'), findsOneWidget);

    await tapAndSettle(tester, find.text('felt good'));
    await tapAndSettle(tester, find.text('Cancel'));
    expect(find.text('felt good'), findsOneWidget);

    await tapAndSettle(tester, find.text('felt good'));
    await tester.enterText(_dialogField, '');
    await tapAndLoad(tester, find.text('Save'));
    expect(find.text('Add note ...'), findsOneWidget);
  });

  testWidgets('the reminder is set from the sheet, or left as it was', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester);
    await _openSheet(tester);

    // The first Cancel is on the clock, the second on the dialog after it.
    await tapAndSettle(tester, find.text('Not set'));
    await tapAndSettle(tester, find.text('Cancel'));
    expect(find.text('Not set'), findsOneWidget);
    await tapAndSettle(tester, find.text('Not set'));
    await tapAndSettle(tester, find.text('OK'));
    await tapAndSettle(tester, find.text('Cancel'));
    expect(find.text('Not set'), findsOneWidget);

    await tapAndSettle(tester, find.text('Not set'));
    await tapAndSettle(tester, find.text('OK'));
    await tapAndLoad(tester, find.text('Confirm'));
    expect(find.text('Not set'), findsNothing);
  });

  testWidgets('the sheet keeps its habit when the list no longer has it', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester);
    await _openSheet(tester);

    await tester.runAsync(() => testDatabase.delete(testDatabase.actions).go());
    await loadDatabase(tester);
    expect(find.textContaining('Reminders'), findsOneWidget);
  });

  testWidgets('a day ahead can only be skipped, not done or failed', (
    tester,
  ) async {
    final container = await pumpToday(tester);
    await addItem(tester);
    container
        .read(selectedDateProvider.notifier)
        .select(today().add(const Duration(days: 1)));
    await loadDatabase(tester);
    await _openSheet(tester);
    expect(find.textContaining('cannot be marked'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Reminders'), findsOneWidget);

    await tapAndLoad(tester, find.text('Skip'));
    expect(find.byIcon(Icons.remove), findsOneWidget);
  });

  testWidgets('a one-off task is only pending or done, and can be edited', (
    tester,
  ) async {
    await pumpToday(tester, routed: true);
    await addItem(tester, kind: ActionKind.oneOff);
    await _openSheet(tester);
    for (final label in ['Fail', 'Skip', 'Reset entry']) {
      expect(find.text(label), findsNothing);
    }

    for (final (action, icon) in [
      ('Done', Icons.check),
      ('Pending', Icons.schedule),
    ]) {
      await tapAndLoad(tester, find.text(action));
      expect(find.textContaining('Reminders'), findsNothing);
      expect(find.byIcon(icon), findsOneWidget);
      await _openSheet(tester);
    }

    // The form gets the reminder just set in the sheet.
    await tapAndSettle(tester, find.text('Not set'));
    await tapAndSettle(tester, find.text('OK'));
    await tapAndLoad(tester, find.text('Confirm'));
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byType(SheetIconBar),
        matching: find.byType(Icon),
      ),
    );
    expect(find.text('Edit task'), findsOneWidget);
    expect(find.text('Not set'), findsNothing);
  });

  testWidgets('a note saved after the sheet is gone changes nothing', (
    tester,
  ) async {
    await pumpToday(tester);
    await addItem(tester);
    await _openSheet(tester);
    await tapAndSettle(tester, find.text('Add note ...'));
    final sheet = tester.element(find.byType(EntrySheet));
    Navigator.of(sheet).removeRoute(ModalRoute.of(sheet)!);
    await tester.pump();
    await tester.enterText(_dialogField, 'late');
    await tapAndLoad(tester, find.text('Save'));
    expect(tester.takeException(), isNull);
  });
}

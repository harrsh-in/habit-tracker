import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/date_picker/month_grid.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/widgets/date_tile.dart';
import 'package:nudge/core/widgets/field_row.dart';
import 'package:nudge/features/create/create_screen.dart';
import 'package:nudge/features/create/month_days_grid.dart';
import 'package:nudge/features/create/repeat_screen.dart';
import 'package:nudge/features/create/save_action.dart';

import 'close_database.dart';
import 'pump_today.dart'
    show
        failWrites,
        loadDatabase,
        sidewaysPhone,
        swipeAndSettle,
        tapAndLoad,
        tapAndSettle,
        useLargeText;

Future<AppDatabase> _pumpCreate(
  WidgetTester tester, {
  ActionKind kind = ActionKind.habit,
}) async {
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(() => closeDatabase(tester, database));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: MaterialApp(home: CreateScreen(kind: kind)),
    ),
  );
  await loadDatabase(tester);
  return database;
}

// A button "Open" that opens the form over it: for a new habit, or for the item [readItem] gives.
Future<AppDatabase> _pumpOpener(
  WidgetTester tester, {
  Future<ActionItem> Function(AppDatabase database)? readItem,
}) async {
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(() => closeDatabase(tester, database));
  final item = await tester.runAsync(() async => readItem?.call(database));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CreateScreen(kind: ActionKind.habit, item: item),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  return database;
}

// Saves a numeric habit.
Future<ActionItem> _saveRun(AppDatabase database) async {
  await saveAction(
    database,
    title: 'Run',
    kind: ActionKind.habit,
    start: today(),
    priority: 3,
    categoryId: 'sports',
    recurrence: const Recurrence(),
    target: 5,
    unit: 'km',
    reminder: (
      time: const TimeOfDay(hour: 12, minute: 0),
      reminder: Reminder.notification,
    ),
  );
  return database.select(database.actions).getSingle();
}

// A saved numeric habit, opened on the edit screen.
Future<(AppDatabase, ActionItem)> _pumpEdit(WidgetTester tester) async {
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(() => closeDatabase(tester, database));
  final item = (await tester.runAsync(() => _saveRun(database)))!;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: MaterialApp(
        home: CreateScreen(kind: item.kind, item: item),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (database, item);
}

Future<void> _tapSave(WidgetTester tester) => tester.runAsync(() async {
  await tester.tap(find.text('Save'));
  await Future<void>.delayed(const Duration(milliseconds: 200));
});

// Picks [day] of the shown month in the date sheet that [row] opens.
Future<void> _pickDay(WidgetTester tester, String row, int day) async {
  await tester.tap(find.text(row));
  await tester.pumpAndSettle();
  // The first match is in the month; grey days of other months come around.
  await tester.tap(
    find
        .descendant(of: find.byType(MonthGrid), matching: find.text('$day'))
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  test('recurrence rule drops unused fields', () {
    expect(const Recurrence().toRule(), '{"type":"daily"}');
    expect(
      const Recurrence(type: RepeatType.weekdays, days: {3, 1}).toRule(),
      '{"type":"weekdays","days":[1,3]}',
    );
    expect(
      const Recurrence(type: RepeatType.times, count: 2).toRule(),
      '{"type":"times","count":2,"period":"week"}',
    );
    expect(
      const Recurrence(
        type: RepeatType.monthDates,
        days: {lastDay, 1},
      ).toRule(),
      '{"type":"monthDates","days":[1,-1]}',
    );
    expect(
      const Recurrence(type: RepeatType.yearly, days: {615, 101}).toRule(),
      '{"type":"yearly","days":[101,615]}',
    );
  });

  testWidgets('repeat screen keeps form data and saves the rule', (
    tester,
  ) async {
    final database = await _pumpCreate(tester);
    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();

    await tester.tap(find.text('Repeat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Specific days of the week'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    // The second tap on Wednesday lets it go again.
    for (final day in ['Wed', 'Mon', 'Wed']) {
      await tester.tap(find.text(day));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);

    await _tapSave(tester);
    final rows = await tester.runAsync(
      () => database.select(database.actions).get(),
    );

    expect(rows!.single.recurrenceRule, '{"type":"weekdays","days":[1]}');
  });

  testWidgets('repeat screen validates and keeps picks', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RepeatScreen(
          initial: Recurrence(type: RepeatType.weekdays, days: {1, 3}),
        ),
      ),
    );
    bool canDone() =>
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed !=
        null;

    // A tap on the chosen option keeps its days.
    await tester.tap(find.text('Specific days of the week'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<DateTile>(find.byType(DateTile))
          .map((tile) => tile.selected),
      [true, false, true, false, false, false, false],
    );

    await tester.tap(find.text('Specific dates of the month'));
    await tester.pumpAndSettle();
    expect(canDone(), isFalse);
    expect(find.text('Pick at least one date.'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Last'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last'));
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Last'), findsOneWidget);
    expect(find.text('Pick at least one date.'), findsNothing);
    expect(canDone(), isTrue);

    await tester.tap(find.text('Some days per period'));
    await tester.pumpAndSettle();
    for (final (text, valid) in [('0', false), ('8', false), ('7', true)]) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle();
      expect(canDone(), valid, reason: text);
      expect(
        find.text('Enter 1 to 7 days per week.'),
        valid ? findsNothing : findsOneWidget,
        reason: text,
      );
    }
  });

  testWidgets('a date of the year is a month, then a day', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RepeatScreen(initial: Recurrence(type: RepeatType.yearly)),
      ),
    );
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.byIcon(Icons.add));
    await tap(find.text('CLOSE'));
    expect(find.text('Pick at least one date.'), findsOneWidget);

    // The arrows change the month, and the title goes back to the months.
    await tap(find.byIcon(Icons.add));
    await tap(find.text('Jan'));
    await tap(find.byTooltip('Previous month'));
    expect(find.text('January'), findsOneWidget);
    await tap(find.byTooltip('Next month'));
    expect(find.text('February'), findsOneWidget);
    await swipeAndSettle(tester, find.byType(MonthDaysGrid), toLeft: false);
    await tap(find.text('January'));
    await tap(find.text('Dec'));
    await tap(find.byTooltip('Next month'));
    expect(find.text('December'), findsOneWidget);
    await tap(find.text('December'));

    // February always has 29 days.
    await tap(find.text('Feb'));
    expect(find.text('30'), findsNothing);
    await tap(find.text('29'));
    expect(find.text('Feb 29'), findsOneWidget);
    expect(find.text('Pick at least one date.'), findsNothing);
  });

  testWidgets('the sheet for a date of the year fits a phone held sideways', (
    tester,
  ) async {
    useLargeText(tester, size: sidewaysPhone);
    await tester.pumpWidget(
      const MaterialApp(
        home: RepeatScreen(initial: Recurrence(type: RepeatType.yearly)),
      ),
    );
    await tester.ensureVisible(find.byIcon(Icons.add));
    await tapAndSettle(tester, find.byIcon(Icons.add));
    await tapAndSettle(tester, find.text('CLOSE'));
    expect(find.text('CLOSE'), findsNothing);
  });

  testWidgets('close on repeat screen keeps the old rule', (tester) async {
    await _pumpCreate(tester);
    await tester.tap(find.text('Repeat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Some days per period'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();

    expect(find.text('Every day'), findsOneWidget);
    expect(find.text('Some days per period'), findsNothing);
  });

  testWidgets('create screen explains a bad target and a failed save', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 1600);
    addTearDown(tester.view.reset);
    final database = await _pumpCreate(tester);
    await tester.enterText(find.byType(TextField).first, 'Run');
    await tester.tap(find.text('Tracking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Numeric'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a target above 0.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), '5');
    await tester.pumpAndSettle();
    expect(find.text('Enter a target above 0.'), findsNothing);
    expect(find.text('Enter a unit, for example km.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(2), 'a' * 21);
    await tester.pumpAndSettle();
    expect(find.text('Enter a unit, for example km.'), findsNothing);
    expect(find.text('a' * 20), findsOneWidget);

    await tester.runAsync(() => database.customStatement('DROP TABLE actions'));
    await _tapSave(tester);
    await tester.pumpAndSettle();
    expect(find.text('Could not save. Try again.'), findsOneWidget);
  });

  testWidgets('edit screen is prefilled and saves in place', (tester) async {
    final (database, item) = await _pumpEdit(tester);
    expect(find.text('Edit habit'), findsOneWidget);
    expect(find.text('Run'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('km'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Run far');
    await tester.pump();
    await _tapSave(tester);
    final rows = await tester.runAsync(
      () => database.select(database.actions).get(),
    );

    expect(rows!.single.actionId, item.actionId);
    expect(rows.single.title, 'Run far');
    expect(rows.single.status, item.status);
  });

  testWidgets('edit screen deletes after a confirmation', (tester) async {
    final (database, _) = await _pumpEdit(tester);
    await tester.ensureVisible(find.text('Delete habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete habit'));
    await tester.pumpAndSettle();
    expect(find.text('Delete habit?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    final rows = await tester.runAsync(
      () => database.select(database.actions).get(),
    );

    expect(rows!.single.deletedAt, isNotNull);
  });

  testWidgets('repeat screen changes the period and removes a picked date', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RepeatScreen(
          initial: Recurrence(type: RepeatType.monthDates, days: {1, 3}),
        ),
      ),
    );
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsNothing);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Some days per period'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Per'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(find.text('Days (1-31)'), findsOneWidget);
  });

  testWidgets('time row shows the saved reminder, edits and clears it', (
    tester,
  ) async {
    await _pumpEdit(tester);
    expect(find.text('12:00 PM · Notification'), findsOneWidget);

    await tester.tap(find.text('Time'));
    await tester.pumpAndSettle();
    // The big time opens the clock. OK keeps the time.
    await tester.tap(find.text('12:00 PM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alarm'));
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('12:00 PM · Alarm'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(FieldRow).at(1),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('12:00 PM · Alarm'), findsNothing);
  });

  testWidgets('a later start date clears the end date', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 1600);
    addTearDown(tester.view.reset);
    await _pumpCreate(tester);
    await tester.tap(find.text('Advanced options'));
    await tester.pumpAndSettle();
    final now = today();
    String format(int day) => const DefaultMaterialLocalizations()
        .formatMediumDate(DateTime(now.year, now.month, day));

    await _pickDay(tester, 'Start', 15);
    await _pickDay(tester, 'End', 20);
    expect(find.text(format(15)), findsOneWidget);
    expect(find.text(format(20)), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(FieldRow, 'End'),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(format(20)), findsNothing);

    await _pickDay(tester, 'End', 20);
    await _pickDay(tester, 'Start', 22);
    expect(find.text(format(22)), findsOneWidget);
    expect(find.text(format(20)), findsNothing);
  });

  testWidgets('a one-off task has one date and no repeat fields', (
    tester,
  ) async {
    final database = await _pumpCreate(tester, kind: ActionKind.oneOff);
    await tester.enterText(find.byType(TextField).first, 'Pay bill');
    await _pickDay(tester, 'Date', 15);
    await tester.tap(find.text('Advanced options'));
    await tester.pumpAndSettle();
    expect(find.text('Priority'), findsOneWidget);
    for (final row in ['Repeat', 'Tracking', 'Start', 'End', 'Type']) {
      expect(find.text(row), findsNothing, reason: row);
    }

    await _tapSave(tester);
    final item = (await tester.runAsync(
      database.select(database.actions).getSingle,
    ))!;
    final now = today();
    expect(item.kind, ActionKind.oneOff);
    expect(item.startDate, isoDate(DateTime(now.year, now.month, 15)));
  });

  testWidgets('type and category are picked from their lists', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 1600);
    addTearDown(tester.view.reset);
    final database = await _pumpCreate(tester);
    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();
    await tester.tap(find.text('Advanced options'));
    await tester.pumpAndSettle();

    for (final (row, option) in [
      ('Type', 'Recurring task'),
      ('Category', 'Work'),
    ]) {
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
    }
    expect(find.text('New recurring task'), findsOneWidget);

    await _tapSave(tester);
    final rows = await tester.runAsync(
      () => database.select(database.actions).get(),
    );

    expect(rows!.single.kind, ActionKind.recurring);
    expect(rows.single.categoryId, 'work');
  });

  testWidgets('closing asks first only when the form was changed', (
    tester,
  ) async {
    await _pumpOpener(tester);
    Future<void> open() async {
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    Future<void> close() async {
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
    }

    await open();
    await close();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('New habit'), findsNothing);

    await open();
    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();
    await close();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);

    await close();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsNothing);
  });

  testWidgets('back during a slow save neither asks nor closes more', (
    tester,
  ) async {
    final database = await _pumpOpener(tester);
    await tapAndSettle(tester, find.text('Open'));
    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();

    // Other writes wait until this transaction ends.
    final slowWrite = Completer<void>();
    unawaited(database.transaction(() => slowWrite.future));
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tapAndSettle(tester, find.byType(CloseButton));
    expect(find.text('Discard changes?'), findsNothing);

    slowWrite.complete();
    await loadDatabase(tester);
    expect(find.text('New habit'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('back during a slow delete closes only the form', (tester) async {
    final database = await _pumpOpener(tester, readItem: _saveRun);
    await tapAndSettle(tester, find.text('Open'));
    await tester.ensureVisible(find.text('Delete habit'));
    await tapAndSettle(tester, find.text('Delete habit'));

    final slowWrite = Completer<void>();
    unawaited(database.transaction(() => slowWrite.future));
    await tapAndSettle(tester, find.text('Delete'));
    // One frame, so the form is still on its way out when the delete is done.
    await tester.tap(find.byType(CloseButton));
    await tester.pump();
    slowWrite.complete();
    await loadDatabase(tester);
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('after a failed save the form can be left again', (tester) async {
    final database = await _pumpCreate(tester);
    await failWrites(tester, 'INSERT', 'actions', database: database);
    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();
    await tapAndLoad(tester, find.text('Save'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
  });

  testWidgets('saves a habit with defaults', (tester) async {
    final database = await _pumpCreate(tester);
    bool isTitleFocused() => tester
        .widget<EditableText>(find.byType(EditableText).first)
        .focusNode
        .hasFocus;
    expect(isTitleFocused(), isTrue);

    expect(find.text('New habit'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();
    expect(find.text('4/50'), findsOneWidget);

    expect(find.text('Priority'), findsNothing);
    await tester.tap(find.text('Advanced options'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Priority'));
    await tester.tap(find.text('Priority'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('P2'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('P2')).style?.color,
      AppColors.light.orange,
    );
    expect(isTitleFocused(), isFalse);

    await _tapSave(tester);
    final rows = await tester.runAsync(
      () => database.select(database.actions).get(),
    );

    expect(rows!.single.title, 'Read');
    expect(rows.single.kind, ActionKind.habit);
    expect(rows.single.priority, 2);
    expect(rows.single.reminder, 'none');
    expect(rows.single.unit, isNull);
  });

  testWidgets('a picker that closes after its form is gone changes nothing', (
    tester,
  ) async {
    // The reminder dialog or a dropdown closes after the form under it was removed.
    final navigatorKey = GlobalKey<NavigatorState>();
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(() => closeDatabase(tester, database));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: MaterialApp(navigatorKey: navigatorKey, home: const SizedBox()),
      ),
    );
    for (final (openPicker, answer) in [
      (['Time', 'OK'], 'Confirm'),
      (['Tracking'], 'Numeric'),
    ]) {
      final formRoute = MaterialPageRoute<void>(
        builder: (_) => const CreateScreen(kind: ActionKind.habit),
      );
      unawaited(navigatorKey.currentState!.push(formRoute));
      await tester.pumpAndSettle();
      for (final label in openPicker) {
        await tapAndSettle(tester, find.text(label));
      }
      navigatorKey.currentState!.removeRoute(formRoute);
      await tester.pump();
      await tapAndSettle(tester, find.text(answer));
      expect(tester.takeException(), isNull, reason: answer);
    }
  });
}

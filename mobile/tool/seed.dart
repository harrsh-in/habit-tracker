import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value;
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/limits.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/features/create/save_action.dart';
import 'package:material_ui/material_ui.dart';

const _done = ItemStatus.done;
const _failed = ItemStatus.failed;
const _skipped = ItemStatus.skipped;

// Fills the phone's database with test data. Started by scripts/seed.sh, which waits for the "Seed done" or "Seed failed" line. It runs inside the app, because only the app can read the database key.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  try {
    final added = await database.transaction(() => _seed(database));
    debugPrint('Seed done: $added added');
  } on Object catch (error) {
    debugPrint('Seed failed: $error');
  } finally {
    await database.close();
  }
}

DateTime _day(int offset) => DateUtils.addDaysToDate(today(), offset);

ReminderValue _at(int hour, int minute, [Reminder reminder = Reminder.none]) =>
    (time: TimeOfDay(hour: hour, minute: minute), reminder: reminder);

Future<int> _seed(AppDatabase database) async {
  var added = 0;

  // [start] and [end] are days from today. [marks] repeats over the scheduled days before today (null leaves a day unmarked), [todayMarks] are the changes of today, one after the other. A numeric item (with a [target]) has [amounts] and [todayAmounts] in their place, and reaches the number of a past day in two steps. [lateMark] is a change made today to the last scheduled day before it.
  Future<void> add(
    ActionKind kind,
    String title,
    String categoryId, {
    int start = 0,
    int? end,
    int priority = defaultPriority,
    ReminderValue? reminder,
    Recurrence recurrence = const Recurrence(),
    double? target,
    String? unit,
    List<ItemStatus?> marks = const [],
    List<ItemStatus> todayMarks = const [],
    ItemStatus? lateMark,
    List<double?> amounts = const [],
    List<double> todayAmounts = const [],
    String? note,
  }) async {
    await saveAction(
      database,
      title: title,
      kind: kind,
      start: _day(start),
      end: end == null ? null : _day(end),
      priority: priority,
      categoryId: categoryId,
      reminder: reminder,
      recurrence: recurrence,
      target: target,
      unit: unit,
    );
    added++;
    if (marks.isEmpty && amounts.isEmpty) return;
    final item = await (database.select(
      database.actions,
    )..where((action) => action.title.equals(title))).getSingle();
    final pastDays = [
      for (var offset = start; offset < 0; offset++)
        if (recurrence.occursOn(_day(offset))) _day(offset),
    ];
    // Makes the changes of [day] one after the other, spread over its hours up to now, so its activity has real times.
    Future<void> log(
      DateTime day, {
      List<ItemStatus> statuses = const [],
      List<double> numbers = const [],
    }) async {
      final writes = [
        for (final status in statuses)
          () => saveEntry(database, item.actionId, day, status: status),
        if (target != null)
          for (final number in numbers)
            () => saveAmount(
              database,
              item.actionId,
              day,
              amount: number,
              target: target,
            ),
      ];
      final hours = clampDate(
        clock.now(),
        day,
        DateUtils.addDaysToDate(day, 1),
      ).difference(day);
      for (final (index, write) in writes.indexed) {
        final time = day.add(hours * ((index + 1) / (writes.length + 1)));
        await withClock(Clock.fixed(time), write);
      }
    }

    for (final (index, day) in pastDays.indexed) {
      await log(
        day,
        statuses: [if (marks.isNotEmpty) ?marks[index % marks.length]],
        numbers: [
          if (amounts.isNotEmpty)
            if (amounts[index % amounts.length] case final amount?) ...[
              (amount / 2).roundToDouble(),
              amount,
            ],
        ],
      );
    }
    if (lateMark != null) {
      await saveEntry(database, item.actionId, pastDays.last, status: lateMark);
    }
    if (note != null) {
      await saveEntry(
        database,
        item.actionId,
        pastDays.last,
        note: Value(note),
      );
    }
    await log(today(), statuses: todayMarks, numbers: todayAmounts);
  }

  // Habits: one per repeat type.
  const habit = ActionKind.habit;
  await add(
    habit,
    'Morning run',
    'sports',
    start: -90,
    priority: 1,
    reminder: _at(6, 0, Reminder.alarm),
    target: 5,
    unit: 'km',
    amounts: [5, 5.5, 6, 2.5, 5, 7.25, null, 5],
    todayAmounts: [2, 5],
    note: 'Felt good, light rain',
  );
  await add(
    habit,
    'Read 10 pages',
    'study',
    start: -45,
    priority: 2,
    reminder: _at(21, 30, Reminder.notification),
    recurrence: const Recurrence(
      type: RepeatType.weekdays,
      days: {1, 2, 3, 4, 5},
    ),
    marks: [_done, _done, null, _done, _failed],
  );
  await add(
    habit,
    'Gym',
    'health',
    start: -60,
    recurrence: const Recurrence(type: RepeatType.times, count: 3),
    marks: [_done, null, _done, null, _done, null, null],
    note: 'Leg day',
  );
  await add(
    habit,
    'Review monthly budget',
    'finance',
    start: -200,
    priority: 3,
    recurrence: const Recurrence(
      type: RepeatType.monthDates,
      days: {1, 15, lastDay},
    ),
    marks: [_done, _done, _failed, _done, _skipped],
  );
  await add(
    habit,
    'No sugar challenge',
    'quit',
    start: -10,
    end: 20,
    marks: [_done],
    todayMarks: [_done, _failed],
    lateMark: _failed,
  );

  // Numeric habits: small, large and decimal numbers. Today is below the target, above the target or not started.
  await add(
    habit,
    'Drink water',
    'health',
    start: -40,
    reminder: _at(8, 0, Reminder.notification),
    target: 8,
    unit: 'glasses',
    amounts: [8, 6, 9, 8, 8, 3, 10],
    todayAmounts: [1, 2, 3],
  );
  await add(
    habit,
    'Walk',
    'sports',
    start: -120,
    priority: 2,
    target: 10000,
    unit: 'steps',
    amounts: [10250, 8400, 12030, null, 10000, 4310, 15600, 11200],
    todayAmounts: [4200, 9100, 12480],
  );
  await add(
    habit,
    'Practice guitar',
    'study',
    start: -60,
    recurrence: const Recurrence(type: RepeatType.weekdays, days: {1, 3, 5, 6}),
    target: 1.5,
    unit: 'hours',
    amounts: [1.5, 0.75, 2, 1.5, null],
    note: 'New chords',
  );
  await add(
    habit,
    'Swim',
    'sports',
    start: -50,
    recurrence: const Recurrence(type: RepeatType.times, count: 2),
    target: 20,
    unit: 'laps',
    amounts: [20, null, null, 24, null, 12, null],
  );

  // Recurring tasks: every repeat type, one ending soon, one not started.
  const recurring = ActionKind.recurring;
  await add(
    recurring,
    'Water the plants',
    'home',
    start: -30,
    reminder: _at(7, 30, Reminder.notification),
  );
  await add(
    recurring,
    'Weekly team report',
    'work',
    start: -30,
    priority: 2,
    reminder: _at(17, 0, Reminder.alarm),
    recurrence: const Recurrence(type: RepeatType.weekdays, days: {1, 3, 5}),
  );
  await add(
    recurring,
    'Pay house rent',
    'finance',
    start: -60,
    priority: 1,
    recurrence: const Recurrence(type: RepeatType.monthDates, days: {1}),
  );
  await add(
    recurring,
    'Renew insurance',
    'other',
    start: -5,
    priority: 3,
    recurrence: Recurrence(
      type: RepeatType.yearly,
      days: {yearlyDate(_day(2).month, _day(2).day), yearlyDate(6, 15)},
    ),
  );
  await add(
    recurring,
    'Call parents',
    'social',
    start: -14,
    end: 3,
    reminder: _at(20, 0),
    recurrence: const Recurrence(type: RepeatType.times, count: 2),
  );
  await add(
    recurring,
    'Clean the kitchen',
    'home',
    start: 1,
    target: 20,
    unit: 'minutes',
  );

  // One-off tasks: past, today and ahead.
  const task = ActionKind.oneOff;
  await add(task, 'Return library books', 'study', start: -3);
  await add(
    task,
    'Submit expense claim',
    'work',
    start: -1,
    priority: 2,
    reminder: _at(11, 0, Reminder.notification),
  );
  await add(
    task,
    'Pay electricity bill',
    'finance',
    priority: 1,
    reminder: _at(10, 0, Reminder.alarm),
  );
  await add(task, 'Buy groceries', 'home', priority: 2);
  await add(
    task,
    'Dentist appointment',
    'health',
    priority: 3,
    reminder: _at(16, 45, Reminder.notification),
  );
  // Close to the title limit, to test wrapping.
  await add(
    task,
    'Prepare slides for the quarterly planning meeting',
    'work',
    reminder: _at(9, 15),
  );
  await add(task, 'Fix bike', 'other');
  await add(
    task,
    'Book train tickets',
    'outdoor',
    start: 1,
    reminder: _at(8, 0, Reminder.alarm),
  );
  await add(task, 'Buy running shoes', 'sports', start: 1, priority: 3);
  await add(task, 'Car service', 'other', start: 4, priority: 2);
  await add(
    task,
    'Online course exam',
    'study',
    start: 10,
    reminder: _at(14, 0, Reminder.alarm),
  );
  await add(task, 'Renew passport', 'other', start: 35);
  return added;
}

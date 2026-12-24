import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/home_widget/answer_home_widget.dart';
import 'package:nudge/core/home_widget/sync_home_widget.dart';
import 'package:nudge/core/recurrence.dart';

import 'fake_phone.dart';
import 'habit_fixtures.dart';

// The list the widget has now. Null without one.
Map<String, Object?>? get _shown {
  final {'data': data as String?} =
      fakePhone.argumentsOf('saveWidgetData').last! as Map<Object?, Object?>;
  return data == null ? null : jsonDecode(data) as Map<String, Object?>;
}

void main() {
  final now = today();
  late AppDatabase database;

  setUp(() async {
    fakePhone.hasWidget = true;
    database = AppDatabase(NativeDatabase.memory());
    await database
        .into(database.actions)
        .insert(habitItem(start: isoDate(now), time: '09:00'));
  });
  tearDown(() => database.close());

  test('with no widget nothing is copied out of the database', () async {
    fakePhone.hasWidget = false;
    await syncHomeWidget(database);
    expect(_shown, isNull);
    expect(fakePhone.argumentsOf('updateWidget'), isEmpty);
  });

  test('the widget gets the list of today, in the order of the app', () async {
    final yesterday = isoDate(DateTime(now.year, now.month, now.day - 1));
    await database.batch(
      (batch) => batch.insertAll(database.actions, [
        habitItem(start: yesterday)
            .copyWith(actionId: 'late', kind: ActionKind.oneOff),
        habitItem(
          start: isoDate(now),
          target: 5,
        ).copyWith(actionId: 'km', recurrenceRule: Value(_onceAWeek)),
      ]),
    );
    await syncHomeWidget(database);

    expect(_shown, {
      'date': isoDate(now),
      'progress': '0 of 3 done',
      'items': [
        {
          'id': 'late',
          'day': yesterday,
          'title': 'Read',
          'time': null,
          'detail': dueOn(DateTime.parse(yesterday), now),
          'status': 'pending',
          'isNumeric': false,
        },
        {
          'id': 'h',
          'day': isoDate(now),
          'title': 'Read',
          'time': '09:00',
          'detail': '',
          'status': 'pending',
          'isNumeric': false,
        },
        {
          'id': 'km',
          'day': isoDate(now),
          'title': 'Read',
          'time': null,
          'detail': '0 of 5 km | 0 of 1 this week',
          'status': 'pending',
          'isNumeric': true,
        },
      ],
    });
    expect(fakePhone.argumentsOf('updateWidget'), hasLength(1));
    expect(
      (fakePhone.argumentsOf('scheduleWidgetUpdates').single!
          as Map<Object?, Object?>)['updateTimes'],
      [DateTime(now.year, now.month, now.day + 1).millisecondsSinceEpoch],
    );
  });

  test('a tap saves the status and gives the widget the new list', () async {
    await answerWidgetTap(
      database,
      Uri.parse('nudge://mark?item=h&day=${isoDate(now)}&status=done'),
    );
    expect(_shown?['progress'], 'All done for today');
  });

  // The address is empty for a new time zone.
  for (final address in ['nudge://refresh', '']) {
    test('"$address" gives a new list and plans again', () async {
      await answerWidgetTap(database, Uri.parse(address));
      expect(_shown?['progress'], '0 of 1 done');
      expect(
        fakePhone.argumentsOf('pendingNotificationRequests'),
        hasLength(1),
      );
    });
  }

  test('after a failed save the widget shows what is stored', () async {
    await database.customStatement(
      "CREATE TRIGGER refuse BEFORE INSERT ON entries BEGIN SELECT RAISE(ABORT, 'refused'); END",
    );
    await answerWidgetTap(
      database,
      Uri.parse('nudge://mark?item=h&day=${isoDate(now)}&status=done'),
    );
    expect(_shown?['progress'], '0 of 1 done');
  });
}

final _onceAWeek = timesPer(1, Period.week).toRule();

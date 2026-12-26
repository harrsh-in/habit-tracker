import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/active_items.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/notifications/answer_notification.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/sync_notifications.dart';
import 'package:nudge/core/pro/apply_item_locks.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/sync/phone_data.dart';

import 'fake_phone.dart';
import 'habit_fixtures.dart';
import 'test_database.dart';

// Far ahead, as the plugin compares with the real clock and refuses a past time.
final _day = DateTime(2099, 12, 22);
final _now = _day.add(const Duration(hours: 8));

const _free = ['a', 'b', 'c', 'd', 'e'];

void main() {
  late AppDatabase database;

  // Six habits with an alarm at 9:00. Nothing tells them apart, so the last one by id is over the limit.
  setUp(() async {
    database = memoryDatabase();
    addTearDown(database.close);
    for (final actionId in [..._free, 'f']) {
      await database
          .into(database.actions)
          .insert(
            habitItem(time: '09:00')
                .copyWith(actionId: actionId, reminder: Reminder.alarm),
          );
    }
    fakePhone.stored.remove('entitlement');
  });

  Future<T> atNow<T>(Future<T> Function() run) =>
      withClock(Clock.fixed(_now), run);

  Future<Set<String>> apply() => atNow(() => applyItemLocks(database));

  Future<List<String>> open() async =>
      [for (final item in await activeItems(database).get()) item.actionId]
        ..sort();

  // The days that [actionId] rings on.
  List<DateTime> daysOf(String actionId) => [
    for (final notification in fakePhone.planned)
      if (notification.actionId == actionId) notification.day,
  ];

  test('a locked item is hidden, and neither rings nor counts', () async {
    await atNow(() => syncNotifications(database));

    expect(await open(), _free);
    expect(daysOf('f'), isEmpty);
    expect(
      fakePhone.planned
          .firstWhere(
            (notification) =>
                notification.channel == NotificationChannel.overview,
          )
          .title,
      'Today: 5 items',
    );
  });

  test('an open list loses an item once it locks', () async {
    final counts = expectLater(
      activeItems(database).watch().map((items) => items.length),
      emitsInOrder([6, 5]),
    );
    await pumpEventQueue();
    await apply();
    await counts;
  });

  test('Pro opens all, and keeps what was chosen', () async {
    await database
        .into(database.itemLocks)
        .insert(ItemLocksCompanion.insert(actionId: 'f', isLocked: false));
    expect(await apply(), {'e'});

    fakePhone.stored['entitlement'] = jsonEncode(lifetimePro);
    expect(await apply(), isEmpty);
    expect(await open(), [..._free, 'f']);
    final lock = await database.select(database.itemLocks).getSingle();
    expect((lock.actionId, lock.isLocked), ('f', false));
  });

  test('deleting an open item opens the best locked one', () async {
    await database
        .into(database.actions)
        .insert(habitItem().copyWith(actionId: 'g'));
    expect(await apply(), {'f', 'g'});

    await (database.update(database.actions)
          ..where((action) => action.actionId.equals('a')))
        .write(const ActionsCompanion(deletedAt: Value(1)));
    expect(await apply(), {'g'});
    expect(await open(), ['b', 'c', 'd', 'e', 'f']);
  });

  test('the marks of the phone decide what stays', () async {
    await atNow(() => saveEntry(database, 'f', _day, status: ItemStatus.done));
    expect(await apply(), {'e'});
  });

  test('a task done long ago takes no place from a habit', () async {
    await (database.update(
      database.actions,
    )..where((action) => action.actionId.equals('a'))).write(
      const ActionsCompanion(
        kind: Value(ActionKind.oneOff),
        startDate: Value('2099-01-01'),
      ),
    );
    await atNow(
      () => saveEntry(database, 'a', DateTime(2099), status: ItemStatus.done),
    );
    expect(await apply(), {'a'});
  });

  test('after a known end date only the free items ring', () async {
    fakePhone.stored['entitlement'] = jsonEncode(
      monthlyPro(_day, status: 'canceled'),
    );
    await atNow(() => syncNotifications(database));

    expect(await open(), [..._free, 'f']);
    expect(daysOf('f'), [_day]);
    expect(daysOf('e'), contains(DateTime(2099, 12, 23)));
  });

  test('a button of a locked item does nothing', () async {
    for (final answer in [markDoneAction, snoozeAction]) {
      await atNow(
        () => answerNotification(
          database,
          AppNotification(
            channel: NotificationChannel.alarm,
            day: _day,
            time: _now,
            title: '',
            body: '',
            actionId: 'f',
          ),
          answer,
        ),
      );
    }
    expect(await database.select(database.entries).get(), isEmpty);
    expect(fakePhone.argumentsOf('zonedSchedule'), isEmpty);
  });

  test('erasing the data takes the locks with it', () async {
    await apply();
    await eraseData(database);
    expect(await database.select(database.itemLocks).get(), isEmpty);
  });
}

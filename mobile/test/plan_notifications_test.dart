import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/plan_notifications.dart';
import 'package:nudge/core/period.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/repeat_type.dart';

import 'habit_fixtures.dart';

// Tuesday, 08:00.
final _now = testToday.add(const Duration(hours: 8));

ActionItem _item({
  String? time = '09:00',
  Reminder reminder = Reminder.notification,
  String? end,
  Recurrence? recurrence,
}) => habitItem(
  time: time,
  end: end,
  rule: recurrence?.toRule(),
).copyWith(reminder: reminder);

List<AppNotification> _plan(
  ActionItem item, {
  Map<String, ItemStatus> marks = const {},
  TimeOfDay? overviewTime,
}) => planNotifications(
  [
    HabitLog(item, [
      for (final mark in marks.entries) entry(mark.key, mark.value),
    ], testToday),
  ],
  _now,
  overviewTime: overviewTime,
);

List<String> _days(List<AppNotification> planned) => [
  for (final notification in planned) isoDate(notification.day),
];

void main() {
  test('a reminder comes at its time on every day ahead', () {
    final planned = _plan(_item());

    expect(planned, hasLength(plannedDays));
    expect(planned.first.time, DateTime(2026, 12, 22, 9));
    expect(planned.first.title, 'Read');
    expect(planned.first.body, '9:00 AM');
    expect(planned.first.channel, NotificationChannel.notification);
    expect(
      _plan(_item(reminder: Reminder.alarm)).first.channel,
      NotificationChannel.alarm,
    );
  });

  test('a time that has passed starts tomorrow', () {
    expect(_days(_plan(_item(time: '07:00'))).first, '2026-12-23');
  });

  test('no time or no reminder plans nothing', () {
    expect(_plan(_item(time: null)), isEmpty);
    expect(_plan(_item(reminder: Reminder.none)), isEmpty);
  });

  test('a day with a result is left out', () {
    for (final status in [
      ItemStatus.done,
      ItemStatus.failed,
      ItemStatus.skipped,
    ]) {
      expect(
        _days(_plan(_item(), marks: {'2026-12-22': status})).first,
        '2026-12-23',
        reason: status.name,
      );
    }
  });

  test('it follows the repeat rule and the end date', () {
    expect(
      _days(
        _plan(
          _item(
            end: '2026-12-31',
            recurrence: const Recurrence(type: RepeatType.weekdays, days: {5}),
          ),
        ),
      ),
      ['2026-12-25'],
    );
  });

  test('a one-off task is only on its date', () {
    final task = _item().copyWith(
      kind: ActionKind.oneOff,
      startDate: '2026-12-24',
    );
    expect(_days(_plan(task)), ['2026-12-24']);
  });

  test('some days per week remind daily until the week has enough', () {
    final item = _item(recurrence: timesPer(2, Period.week));

    expect(
      _days(_plan(item, marks: {'2026-12-21': ItemStatus.done})).first,
      '2026-12-22',
    );
    // Both are done, so the next one is on Monday.
    expect(
      _days(
        _plan(
          item,
          marks: {'2026-12-21': ItemStatus.done, '2026-12-22': ItemStatus.done},
        ),
      ).first,
      '2026-12-28',
    );
  });

  test('the overview lists the whole day, early and done items too', () {
    const overviewTime = TimeOfDay(hour: 10, minute: 0);
    final early = habitItem(time: '05:00');
    final [first, ...] = planNotifications(
      [
        HabitLog(early, [entry('2026-12-22', ItemStatus.done)], testToday),
        HabitLog(habitItem().copyWith(title: 'Gym'), const [], testToday),
      ],
      _now,
      overviewTime: overviewTime,
    );
    expect(first.channel, NotificationChannel.overview);
    expect(first.time, DateTime(2026, 12, 22, 10));
    expect(first.title, 'Today: 2 items');
    expect(first.body, '05:00 Read\nGym');

    final ending = _plan(
      habitItem(end: '2026-12-22'),
      overviewTime: overviewTime,
    );
    expect(ending.first.title, 'Today: 1 item');
    expect(ending.last.title, 'Nothing planned today.');
  });

  test('only the soonest ones are planned when there are too many', () {
    final planned = planNotifications([
      for (var index = 0; index < 10; index++)
        HabitLog(_item(), const [], testToday),
    ], _now);

    expect(planned, hasLength(maxPlannedNotifications));
    expect(isoDate(planned.last.day), '2027-01-10');
  });
}

import 'dart:convert';

import 'package:nudge/core/dates.dart';
import 'package:nudge/core/day/day_item.dart';
import 'package:nudge/core/day/goal_label.dart';
import 'package:nudge/core/day/progress_label.dart';
import 'package:nudge/core/number_format.dart';

// What TodayWidget.kt draws: the list of [day] as JSON. The time is sent as stored, as only Android knows the 12 or 24-hour setting of the phone while the app is closed.
String homeWidgetData(List<DayItem> items, DateTime day) => jsonEncode({
  'date': isoDate(day),
  'progress': progressLabel([
    for (final dayItem in items)
      if (dayItem.isCounted) dayItem.status,
  ], isToday: true),
  'items': [
    for (final DayItem(:item, :entry, :goal, :status, day: itemDay, :isLate)
        in items)
      {
        'id': item.actionId,
        'day': isoDate(itemDay),
        'title': item.title,
        'time': item.scheduledTime,
        'detail': [
          if (entry?.target ?? item.target case final target?)
            item.progressLabel(entry?.amount ?? 0, target),
          if (goal != null) goalLabel(goal, day),
          if (isLate) dueOn(itemDay, day),
        ].join(' | '),
        'status': status.name,
        // Needs a number, which only the app can ask for.
        'isNumeric': item.target != null,
      },
  ],
});

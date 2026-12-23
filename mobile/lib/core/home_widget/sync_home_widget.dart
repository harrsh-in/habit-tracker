import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/day/day_item.dart';
import 'package:nudge/core/day/watch_day_entries.dart';
import 'package:nudge/core/day/watch_day_items.dart';
import 'package:nudge/core/day/watch_period_goals.dart';
import 'package:nudge/core/home_widget/home_widget_data.dart';

const _key = 'today';
const _receiver = 'com.harrsh.nudge.TodayWidgetReceiver';

// Gives the home screen widget the list of today. The widget cannot open the encrypted database, so it gets a copy in the private storage of the app. With no widget on the home screen there is no copy.
Future<void> syncHomeWidget(AppDatabase database) async {
  if ((await HomeWidget.getInstalledWidgets()).isEmpty) {
    await HomeWidget.saveWidgetData<String>(_key, null);
    return;
  }
  final day = today();
  final items = await watchDayItems(database, date: day, today: day).first;
  final entries = await watchDayEntries(database, day).first;
  final goals = await watchPeriodGoals(
    database,
    items,
    date: day,
    today: day,
  ).first;
  await HomeWidget.saveWidgetData(
    _key,
    homeWidgetData(
      sortDay([
        for (final item in items)
          DayItem(
            item,
            date: day,
            today: day,
            entry: entries[item.actionId],
            goal: goals[item.actionId],
          ),
      ]),
      day,
    ),
  );
  // At midnight the widget sees that its list is an old one, and asks for a new one.
  await HomeWidget.scheduleWidgetUpdates([
    DateUtils.addDaysToDate(day, 1),
  ], qualifiedAndroidName: _receiver);
  await HomeWidget.updateWidget(qualifiedAndroidName: _receiver);
}

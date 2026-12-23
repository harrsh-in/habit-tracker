import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_route.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_tab.dart';

// Opens [item] full screen: a habit or a recurring task on [tab] and [month] (null is the current one), a one-off task in the edit form, as it has no calendar or statistics.
Future<void> openItem(
  GoRouter router,
  ActionItem item,
  HabitTab tab, {
  DateTime? month,
}) {
  if (item.kind == ActionKind.oneOff) {
    return router.pushNamed<void>(AppRoute.edit.name, extra: item);
  }
  tab.logOpened();
  return router.pushNamed<void>(
    AppRoute.habit.name,
    pathParameters: {'actionId': item.actionId},
    queryParameters: {
      'tab': tab.name,
      if (month != null) 'month': isoDate(month),
    },
  );
}

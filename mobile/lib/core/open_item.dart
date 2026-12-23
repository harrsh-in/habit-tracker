import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/habit_tab.dart';

// Opens [item] full screen: a habit or a recurring task on [tab] and [month], a one-off task in the edit form, as it has no calendar or statistics.
Future<void> openItem(
  GoRouter router,
  ActionItem item,
  HabitTab tab, {
  DateTime? month,
}) => item.kind == ActionKind.oneOff
    ? router.push<void>('/edit', extra: item)
    : router.push<void>(tab.path(item.actionId, month: month));

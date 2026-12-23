import 'package:habit_tracker/core/app_icons.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:material_ui/material_ui.dart' show IconData, Icons;

// The tabs of the habit screen, named in its address: `/habit/<actionId>?tab=stats`.
enum HabitTab {
  calendar('Calendar', calendarIcon),
  stats('Statistics', Icons.bar_chart),
  edit('Edit', Icons.edit_outlined);

  const HabitTab(this.label, this.icon);

  final String label;
  final IconData icon;

  // An unknown or missing name opens the calendar.
  static HabitTab parse(String? name) =>
      values.asNameMap()[name] ?? HabitTab.calendar;

  // With [month] the Calendar and Statistics tabs open on it, else on the current one.
  String path(String actionId, {DateTime? month}) =>
      '/habit/$actionId?tab=$name${month == null ? '' : '&month=${isoDate(month)}'}';
}

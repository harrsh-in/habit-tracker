import 'package:material_ui/material_ui.dart' show IconData, Icons;
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/usage_data/collection.dart';

// The tabs of the habit screen, named in its address: `/habit/<actionId>?tab=stats`.
enum HabitTab {
  calendar('Calendar', calendarIcon),
  stats('Statistics', Icons.bar_chart),
  edit('Edit', Icons.edit_outlined);

  const HabitTab(this.label, this.icon);

  final String label;
  final IconData icon;

  void logOpened() => logEvent(UsageEvent.habitTabOpened, {'tab': name});

  // An unknown or missing name opens the calendar.
  static HabitTab parse(String? name) =>
      values.asNameMap()[name] ?? HabitTab.calendar;
}

// The tabs of the habit screen, named in its address: `/habit/<actionId>?tab=stats`.
enum HabitTab {
  calendar('Calendar'),
  stats('Statistics'),
  edit('Edit');

  const HabitTab(this.label);

  final String label;

  // An unknown or missing name opens the calendar.
  static HabitTab parse(String? name) =>
      values.asNameMap()[name] ?? HabitTab.calendar;

  String path(String actionId) => '/habit/$actionId?tab=$name';
}

import 'package:habit_tracker/core/dates.dart';

// `done`, `failed` and `skipped` are stored by name in the entries table.
// `pending` is a day with no result yet. `upcoming` is never stored: it is a
// pending day that is still in the future.
enum ItemStatus {
  pending('Not done'),
  upcoming('Upcoming'),
  done('Done'),
  failed('Failed'),
  skipped('Skipped');

  const ItemStatus(this.label);

  final String label;

  // No completion data yet: every item is waiting, and faint on a future date.
  static ItemStatus forDate(DateTime date) =>
      date.isAfter(today()) ? upcoming : pending;
}

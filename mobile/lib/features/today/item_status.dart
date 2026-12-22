import 'package:habit_tracker/core/dates.dart';

enum ItemStatus {
  pending('Not done'),
  upcoming('Upcoming'),
  done('Done'),
  failed('Failed');

  const ItemStatus(this.label);

  final String label;

  // No completion data yet: every item is waiting, and faint on a future date.
  static ItemStatus forDate(DateTime date) =>
      date.isAfter(today()) ? upcoming : pending;
}

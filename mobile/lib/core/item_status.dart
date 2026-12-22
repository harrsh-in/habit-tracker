import 'package:habit_tracker/core/database.dart';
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

  // A pending day, faint when it is still in the future.
  static ItemStatus forDate(DateTime date) =>
      date.isAfter(today()) ? upcoming : pending;

  // The result an entry holds. Null when there is no entry, it was reset, or
  // it only holds a note.
  static ItemStatus? resultOf(Entry? e) =>
      e == null || e.deletedAt != null || e.status == pending.name
      ? null
      : values.byName(e.status);
}

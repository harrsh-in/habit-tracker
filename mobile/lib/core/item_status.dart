import 'package:habit_tracker/core/database.dart';

// What a screen reader says for a day that shows its status only as a color: "22, Done".
String dayLabel(DateTime day, ItemStatus? status) =>
    [day.day, ?status?.label].join(', ');

// `done`, `failed` and `skipped` are stored by name in the entries table. `pending` is a day with no result yet. `upcoming` is never stored: it is a pending day that is still in the future.
enum ItemStatus {
  pending('Not done'),
  upcoming('Upcoming'),
  done('Done'),
  failed('Failed'),
  skipped('Skipped');

  const ItemStatus(this.label);

  final String label;

  // A pending day, faint when it is still after [now].
  static ItemStatus forDate(DateTime date, DateTime now) =>
      date.isAfter(now) ? upcoming : pending;

  // The result an entry holds. Null when there is no entry, it was reset, or it only holds a note.
  static ItemStatus? resultOf(Entry? entry) =>
      entry == null || entry.deletedAt != null || entry.status == pending.name
      ? null
      : values.byName(entry.status);
}

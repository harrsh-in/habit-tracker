import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';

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

  // What is stored for the number of a day: done from the target up, else pending, as the day can still reach it.
  static ItemStatus forAmount(double amount, double target) =>
      amount >= target ? done : pending;

  // How [day] shows: the result its [entry] holds, else pending or upcoming.
  static ItemStatus on(DateTime day, Entry? entry, DateTime today) =>
      resultOf(entry, today) ?? forDate(day, today);

  // The result an entry holds on [today]. Null when there is no entry, it was reset, or it has no result yet. A number below the target is open today and failed once the day is past (user choice).
  static ItemStatus? resultOf(Entry? entry, DateTime today) {
    if (entry == null || entry.deletedAt != null) return null;
    if (entry.status != pending) return entry.status;
    final isPast = entry.date.compareTo(isoDate(today)) < 0;
    return isPast && (entry.amount ?? 0) > 0 ? failed : null;
  }
}

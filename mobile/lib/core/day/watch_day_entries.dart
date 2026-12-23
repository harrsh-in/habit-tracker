import 'package:drift/drift.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';

// The entries of [date], by item id. Of a single task it is the entry of its own date, as a late one shows on today.
Stream<Map<String, Entry>> watchDayEntries(
  AppDatabase database,
  DateTime date,
) {
  final (entries, actions) = (database.entries, database.actions);
  final isOneOff = actions.kind.equalsValue(ActionKind.oneOff);
  final query =
      database.select(entries).join([
        innerJoin(
          actions,
          actions.actionId.equalsExp(entries.actionId),
          useColumns: false,
        ),
      ])..where(
        (isOneOff & entries.date.equalsExp(actions.startDate)) |
            (isOneOff.not() & entries.date.equals(isoDate(date))),
      );
  return query
      .map((row) => row.readTable(entries))
      .watch()
      .map((rows) => {for (final entry in rows) entry.actionId: entry});
}

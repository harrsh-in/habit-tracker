import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/features/today/selected_date.dart';

// The entries of the selected date, by item id. Of a single task it is the entry of its own date, as a late one shows on today.
final dayEntriesProvider = StreamProvider<Map<String, Entry>>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  final selectedIsoDate = isoDate(providerRef.watch(selectedDateProvider));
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
            (isOneOff.not() & entries.date.equals(selectedIsoDate)),
      );
  return query
      .map((row) => row.readTable(entries))
      .watch()
      .map((rows) => {for (final entry in rows) entry.actionId: entry});
});

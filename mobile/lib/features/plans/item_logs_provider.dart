import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/active_items.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/today_provider.dart';

final _itemsProvider = StreamProvider.family<List<ActionItem>, ActionKind>(
  (providerRef, kind) => (activeItems(
    providerRef.watch(databaseProvider),
  )..where((action) => action.kind.equalsValue(kind))).watch(),
);

// The locked items of one kind, in Home order.
final lockedItemsProvider = StreamProvider.family<List<ActionItem>, ActionKind>(
  (providerRef, kind) => (lockedItems(
    providerRef.watch(databaseProvider),
  )..where((action) => action.kind.equalsValue(kind))).watch(),
);

// Every entry, by item id. One read for all the tabs: a join per tab would repeat the whole item on each of its entries.
final _entriesProvider = StreamProvider<Map<String, List<Entry>>>((
  providerRef,
) {
  final database = providerRef.watch(databaseProvider);
  return database.select(database.entries).watch().map(entriesByItem);
});

// Every item of one kind, whatever its dates, in Home order, with all its entries. Read together: a card that loaded its own entries would be empty for a moment each time it scrolls back into view.
final itemLogsProvider =
    Provider.family<AsyncValue<List<HabitLog>>, ActionKind>((
      providerRef,
      kind,
    ) {
      final now = providerRef.watch(todayProvider);
      final itemsAsync = providerRef.watch(_itemsProvider(kind));
      final entriesAsync = providerRef.watch(_entriesProvider);
      final entriesOf = entriesAsync.value;
      if (entriesOf == null || entriesAsync.hasError) {
        return entriesAsync.whenData((_) => const []);
      }
      return itemsAsync.whenData(
        (items) => [
          for (final item in items)
            HabitLog(item, entriesOf[item.actionId] ?? const [], now),
        ],
      );
    });

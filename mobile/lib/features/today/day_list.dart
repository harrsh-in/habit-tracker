import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/features/today/day_entries.dart';
import 'package:habit_tracker/features/today/day_items.dart';
import 'package:habit_tracker/features/today/empty_day.dart';
import 'package:habit_tracker/features/today/entry_sheet.dart';
import 'package:habit_tracker/features/today/item_row.dart';
import 'package:habit_tracker/features/today/row_metrics.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:habit_tracker/features/today/swipeable_row.dart';
import 'package:material_ui/material_ui.dart';

// The items of the selected date, one flat list with a hairline under each title (not under the tile). A habit opens its entry sheet on tap.
class DayList extends ConsumerWidget {
  const DayList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(dayItemsProvider);
    final entriesAsync = ref.watch(dayEntriesProvider);
    // Riverpod keeps the last list after an error, so check it first.
    if (itemsAsync.hasError || entriesAsync.hasError) return const LoadError();
    final items = itemsAsync.value;
    if (items == null) return const SizedBox.shrink();
    if (items.isEmpty) return const EmptyDay();
    final date = ref.watch(selectedDateProvider);
    final now = ref.watch(todayProvider);
    final entries = entriesAsync.value ?? const {};
    return ListView.separated(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return SwipeableRow(
          item: item,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: item.kind == habitKind
                ? () => showEntrySheet(context, item, date)
                : null,
            child: ItemRow(
              item: item,
              status:
                  ItemStatus.resultOf(entries[item.id]) ??
                  ItemStatus.forDate(date, now),
            ),
          ),
        );
      },
      separatorBuilder: (_, _) => const Hairline(indent: rowDividerInset),
    );
  }
}

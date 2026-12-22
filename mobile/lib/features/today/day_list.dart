import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/features/today/day_items.dart';
import 'package:habit_tracker/features/today/empty_day.dart';
import 'package:habit_tracker/features/today/item_row.dart';
import 'package:habit_tracker/features/today/item_status.dart';
import 'package:habit_tracker/features/today/row_metrics.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:habit_tracker/features/today/swipeable_row.dart';
import 'package:material_ui/material_ui.dart';

// The items of the selected date, one flat list with a hairline under each
// title (not under the tile).
class DayList extends ConsumerWidget {
  const DayList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(dayItemsProvider).value;
    if (items == null) return const SizedBox.shrink();
    if (items.isEmpty) return const EmptyDay();
    final status = ItemStatus.forDate(ref.watch(selectedDateProvider));
    return ListView.separated(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      itemCount: items.length,
      itemBuilder: (context, i) => SwipeableRow(
        item: items[i],
        child: ItemRow(item: items[i], status: status),
      ),
      separatorBuilder: (_, _) => const Hairline(indent: rowDividerInset),
    );
  }
}

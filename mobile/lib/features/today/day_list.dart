import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/core/widgets/empty_state.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/features/today/add_sheet.dart';
import 'package:habit_tracker/features/today/day_entries.dart';
import 'package:habit_tracker/features/today/day_items.dart';
import 'package:habit_tracker/features/today/day_progress.dart';
import 'package:habit_tracker/features/today/day_rows.dart';
import 'package:habit_tracker/features/today/entry_sheet.dart';
import 'package:habit_tracker/features/today/item_row.dart';
import 'package:habit_tracker/features/today/met_goals.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:habit_tracker/features/today/swipeable_row.dart';
import 'package:material_ui/material_ui.dart';

// How many items of the selected date are done, then the items, one flat list with a hairline under each title (not under the tile). A row opens its entry sheet on tap. A sliver, as it scrolls together with the dates.
class DayList extends ConsumerWidget {
  const DayList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final itemsAsync = widgetRef.watch(dayItemsProvider);
    final entriesAsync = widgetRef.watch(dayEntriesProvider);
    // Riverpod keeps the last list after an error, so check it first.
    if (itemsAsync.hasError || entriesAsync.hasError) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: LoadError(),
      );
    }
    final date = widgetRef.watch(selectedDateProvider);
    final now = widgetRef.watch(todayProvider);
    // While a new date loads, Riverpod still gives the rows of the old one. They are not shown, or the change of date would look like rows being deleted and added.
    final items = itemsAsync.isLoading || entriesAsync.isLoading
        ? null
        : itemsAsync.value;
    final entries = entriesAsync.value ?? const {};
    final metGoals = widgetRef.watch(metGoalsProvider).value ?? const {};
    ItemStatus statusOf(ActionItem item) =>
        ItemStatus.resultOf(entries[item.actionId], now) ??
        ItemStatus.forDate(date, now);
    return FadeOnChange(
      isSliver: true,
      value: (date, items == null),
      child: items == null
          ? const SliverToBoxAdapter()
          // The list stays above the empty text, so the last row can shrink away and the first one can grow in.
          : SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: DayProgress([
                    for (final item in items)
                      // With its goal met, an item not done today is not waiting for anything.
                      if (statusOf(item) == ItemStatus.done ||
                          !metGoals.contains(item.actionId))
                        statusOf(item),
                  ]),
                ),
                DayRows(
                  items: items,
                  rowBuilder: (item) => SwipeableRow(
                    item: item,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showEntrySheet(context, item, date),
                      child: ItemRow(
                        item: item,
                        status: statusOf(item),
                        entry: entries[item.actionId],
                      ),
                    ),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AnimatedSwitcher(
                    duration: slideDuration,
                    child: items.isEmpty
                        ? EmptyState(
                            'Nothing on this day.',
                            onAdd: () => showAddSheet(context),
                          )
                        : null,
                  ),
                ),
              ],
            ),
    );
  }
}

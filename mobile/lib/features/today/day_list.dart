import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/widgets/empty_state.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/load_error.dart';
import 'package:nudge/core/widgets/tappable.dart';
import 'package:nudge/features/today/add_sheet.dart';
import 'package:nudge/features/today/day_entries.dart';
import 'package:nudge/features/today/day_items.dart';
import 'package:nudge/features/today/day_progress.dart';
import 'package:nudge/features/today/day_rows.dart';
import 'package:nudge/features/today/entry_sheet.dart';
import 'package:nudge/features/today/item_row.dart';
import 'package:nudge/features/today/period_goals.dart';
import 'package:nudge/features/today/selected_date.dart';
import 'package:nudge/features/today/sort_day.dart';
import 'package:nudge/features/today/swipeable_row.dart';

// How many items of the selected date are done, then the items, one flat list with a hairline under each title (not under the tile). A row opens its entry sheet on tap. A sliver, as it scrolls together with the dates.
class DayList extends ConsumerWidget {
  const DayList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final itemsAsync = widgetRef.watch(dayItemsProvider);
    final entriesAsync = widgetRef.watch(dayEntriesProvider);
    final goalsAsync = widgetRef.watch(periodGoalsProvider);
    // Riverpod keeps the last list after an error, so check it first.
    if (itemsAsync.hasError || entriesAsync.hasError || goalsAsync.hasError) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: LoadError(),
      );
    }
    final date = widgetRef.watch(selectedDateProvider);
    final now = widgetRef.watch(todayProvider);
    // While a new date loads, Riverpod still gives the rows of the old one. They are not shown, or the change of date would look like rows being deleted and added.
    final isLoading =
        itemsAsync.isLoading ||
        entriesAsync.isLoading ||
        goalsAsync.value?.date != date;
    final entries = entriesAsync.value ?? const {};
    final goals = goalsAsync.value?.goals ?? const {};
    ItemStatus statusOf(ActionItem item) =>
        ItemStatus.resultOf(entries[item.actionId], now) ??
        ItemStatus.forDate(item.dayOn(date), now);
    // With its goal met, an item not done on this day is not waiting for anything.
    bool isGoalMet(ActionItem item) => switch (goals[item.actionId]) {
      (:final done, :final target, period: _) => done >= target,
      null => false,
    };
    bool isLate(ActionItem item) => item.dayOn(date) != date;
    final items = isLoading
        ? null
        : sortDay(
            itemsAsync.value ?? const [],
            isLate: isLate,
            isFinished: (item) =>
                isGoalMet(item) ||
                !const [
                  ItemStatus.pending,
                  ItemStatus.upcoming,
                ].contains(statusOf(item)),
          );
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
                      if (statusOf(item) == ItemStatus.done || !isGoalMet(item))
                        statusOf(item),
                  ], isToday: date == now),
                ),
                DayRows(
                  items: items,
                  rowBuilder: (item) => SwipeableRow(
                    item: item,
                    child: Tappable(
                      onTap: () =>
                          showEntrySheet(context, item, item.dayOn(date)),
                      child: ItemRow(
                        item: item,
                        day: item.dayOn(date),
                        status: statusOf(item),
                        entry: entries[item.actionId],
                        goal: goals[item.actionId],
                        late: isLate(item),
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

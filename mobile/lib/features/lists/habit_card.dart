import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/categories.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/core/widgets/item_header.dart';
import 'package:habit_tracker/core/widgets/meta_chip.dart';
import 'package:habit_tracker/core/widgets/month_row.dart';
import 'package:habit_tracker/features/lists/card_day.dart';
import 'package:habit_tracker/features/lists/habit_card_footer.dart';
import 'package:habit_tracker/features/lists/status_sheet.dart';
import 'package:material_ui/material_ui.dart';

// One habit: how often it repeats, the days of [month], its streak and score, and the way to its other screens. A tap on a day changes the status of that day.
class HabitCard extends ConsumerWidget {
  const HabitCard({required this.log, required this.month, super.key});

  final HabitLog log;
  final DateTime month;

  Future<void> _pickStatus(
    BuildContext context,
    WidgetRef widgetRef,
    DateTime day,
  ) async {
    final status = await showStatusSheet(
      context,
      item: log.item,
      day: day,
      selected: log.results[isoDate(day)] ?? ItemStatus.pending,
    );
    if (status == null || !context.mounted) return;
    await saveEntry(
      widgetRef.read(databaseProvider),
      log.item.actionId,
      day,
      status: status,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(largeRadius),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              space16,
              space16,
              space16,
              space12,
            ),
            child: ItemHeader(
              item: log.item,
              // The chip takes the category color (user choice, from the screenshot).
              chip: MetaChip(
                log.recurrence.summary,
                color: categoryStyle(colors, log.item.category).color,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: space12),
            child: MonthRow(
              // Keeps the place of the row when the card scrolls out of view and back.
              key: PageStorageKey((log.item.actionId, month)),
              month: month,
              today: log.today,
              extent: tapTargetSize,
              // Today at the end, so the row opens on the days that can be marked.
              anchor: 1,
              dayBuilder: (day) => CardDay(
                log: log,
                day: day,
                onTap: (day) => _pickStatus(context, widgetRef, day),
              ),
            ),
          ),
          const SizedBox(height: space12),
          const Hairline(),
          HabitCardFooter(log: log, month: month),
        ],
      ),
    );
  }
}

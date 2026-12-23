import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/widgets/month_row.dart';
import 'package:habit_tracker/features/lists/card_action.dart';
import 'package:habit_tracker/features/lists/card_day.dart';
import 'package:habit_tracker/features/lists/habit_figures.dart';
import 'package:habit_tracker/features/lists/list_card.dart';
import 'package:habit_tracker/features/lists/status_sheet.dart';
import 'package:material_ui/material_ui.dart';

// One habit or recurring task: how often it repeats, the days of [month], its numbers, and the way to its other screens, which open on [month] too. A tap on a day changes the status of that day.
class HabitCard extends ConsumerWidget {
  const HabitCard({required this.log, required this.month, super.key});

  final HabitLog log;
  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) => ListCard(
    item: log.item,
    chip: log.recurrence.summary,
    body: MonthRow(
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
        onTap: (day) => changeStatus(context, widgetRef, log, day),
      ),
    ),
    figures: habitFigures(context.colors, LogSpan(log, Period.month, month)),
    actions: [
      for (final tab in HabitTab.values)
        CardAction(item: log.item, tab: tab, month: month),
    ],
  );
}

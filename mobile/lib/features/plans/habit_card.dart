import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/log_span.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/widgets/month_row.dart';
import 'package:nudge/core/widgets/status_sheet.dart';
import 'package:nudge/features/plans/card_action.dart';
import 'package:nudge/features/plans/card_day.dart';
import 'package:nudge/features/plans/habit_figures.dart';
import 'package:nudge/features/plans/plan_card.dart';

// One habit or recurring task: how often it repeats, the days of [month], its numbers, and the way to its other screens, which open on [month] too. A month ahead has no results yet, so only Edit is left there. A tap on a day changes the status of that day.
class HabitCard extends ConsumerWidget {
  const HabitCard({required this.log, required this.month, super.key});

  final HabitLog log;
  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) => PlanCard(
    item: log.item,
    chip: log.recurrence.summary,
    body: MonthRow(
      // Keeps the place of the row when the card scrolls out of view and back.
      key: PageStorageKey((log.item.actionId, month)),
      month: month,
      focusDay: log.today,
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
        if (tab == HabitTab.edit || !month.isAfter(log.today))
          CardAction(item: log.item, tab: tab, month: month),
    ],
  );
}

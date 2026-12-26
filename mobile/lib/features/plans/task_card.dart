import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/status_style.dart';
import 'package:nudge/core/widgets/status_sheet.dart';
import 'package:nudge/core/widgets/tappable.dart';
import 'package:nudge/features/plans/card_action.dart';
import 'package:nudge/features/plans/card_figure.dart';
import 'package:nudge/features/plans/plan_card.dart';

// One single task: its date and time, and its status. A tap changes the status, but not before its day has come.
class TaskCard extends ConsumerWidget {
  const TaskCard(this.log, {super.key});

  final HabitLog log;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final HabitLog(:item, :start, :today) = log;
    final status = log.statusOn(start) ?? ItemStatus.pending;
    final (:icon, :color, solid: _, fill: _) = statusStyle(
      context.colors,
      status,
    );
    return Tappable(
      onTap: start.isAfter(today)
          ? null
          : () => changeStatus(context, widgetRef, log, start),
      child: PlanCard(
        item: item,
        chip: [
          dateTitle(start, today),
          ?item.reminderValue?.time.format(context),
        ].join(', '),
        figures: Wrap(
          children: [
            CardFigure(
              icon: icon,
              name: 'Status',
              value: statusName(status),
              // The color of a day ahead is too faint to read as text.
              color: status == ItemStatus.upcoming
                  ? context.colors.muted
                  : color,
            ),
          ],
        ),
        actions: [CardAction(item: item, tab: HabitTab.edit)],
      ),
    );
  }
}

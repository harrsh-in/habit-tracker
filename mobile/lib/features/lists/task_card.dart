import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/features/lists/card_action.dart';
import 'package:habit_tracker/features/lists/card_figure.dart';
import 'package:habit_tracker/features/lists/list_card.dart';
import 'package:habit_tracker/features/lists/status_sheet.dart';
import 'package:material_ui/material_ui.dart';

// One single task: its date and time, and its status. A tap changes the status, but not before its day has come.
class TaskCard extends ConsumerWidget {
  const TaskCard(this.log, {super.key});

  final HabitLog log;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final HabitLog(:item, :start, :today) = log;
    final status = log.statusOn(start) ?? ItemStatus.pending;
    final (:icon, :color, fill: _) = statusStyle(context.colors, status);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: start.isAfter(today)
          ? null
          : () => changeStatus(context, widgetRef, log, start),
      child: ListCard(
        item: item,
        chip: [
          dateTitle(start, today),
          ?item.reminderValue?.time.format(context),
        ].join(', '),
        figures: [
          CardFigure(
            icon: icon,
            name: 'Status',
            value: statusNames[status] ?? status.label,
            // The color of a day ahead is too faint to read as text.
            color: status == ItemStatus.upcoming ? context.colors.muted : color,
          ),
        ],
        actions: [CardAction(item: item, tab: HabitTab.edit)],
      ),
    );
  }
}

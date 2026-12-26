import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/now_provider.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/widgets/meta_chip.dart';
import 'package:nudge/features/today/due_color.dart';

// The time of an item on [day], with its reminder icon, in the color of [dueColor].
class TimeChip extends ConsumerWidget {
  const TimeChip({
    required this.value,
    required this.day,
    required this.status,
    required this.goal,
    super.key,
  });

  final ReminderValue value;
  final DateTime day;
  final ItemStatus status;
  final PeriodGoal? goal;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final (:time, :reminder) = value;
    final now = widgetRef.watch(nowProvider);
    return MetaChip(
      MaterialLocalizations.of(context).formatTimeOfDay(
        time,
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      ),
      icon: reminder == Reminder.none ? null : reminder.icon,
      color: dueColor(
        context.colors,
        day: day,
        time: time,
        status: status,
        goal: goal,
        now: now,
      ),
    );
  }
}

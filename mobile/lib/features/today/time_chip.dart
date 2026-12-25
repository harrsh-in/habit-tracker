import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/now_provider.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/widgets/meta_chip.dart';
import 'package:nudge/features/today/due_color.dart';

// The time of an item on [day], with its reminder icon. It takes the color of [dueColor] until the item has a result. With a [goal] per period only today is marked, as a single day is never missed.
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
      color: switch (status) {
        ItemStatus.pending when goal == null || DateUtils.isSameDay(day, now) =>
          dueColor(
            context.colors,
            day.copyWith(hour: time.hour, minute: time.minute),
            now,
          ),
        _ => null,
      },
    );
  }
}

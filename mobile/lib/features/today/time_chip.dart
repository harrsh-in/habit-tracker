import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/now_provider.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/widgets/meta_chip.dart';
import 'package:habit_tracker/features/today/due_color.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:material_ui/material_ui.dart';

// The time of an item on the selected date, with its reminder icon. It takes the color of [dueColor] until the item has a result.
class TimeChip extends ConsumerWidget {
  const TimeChip({required this.value, required this.status, super.key});

  final ReminderValue value;
  final ItemStatus status;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final (:time, :reminder) = value;
    final due = widgetRef
        .watch(selectedDateProvider)
        .copyWith(hour: time.hour, minute: time.minute);
    return MetaChip(
      MaterialLocalizations.of(context).formatTimeOfDay(
        time,
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      ),
      icon: reminder == Reminder.none ? null : reminder.icon,
      color: switch (status) {
        ItemStatus.pending || ItemStatus.inProgress => dueColor(
          context.colors,
          due,
          widgetRef.watch(nowProvider),
        ),
        _ => null,
      },
    );
  }
}

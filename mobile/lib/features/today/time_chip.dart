import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/now_provider.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/widgets/meta_chip.dart';
import 'package:nudge/features/today/due_color.dart';

// The time of an item on [day], with its reminder icon. It takes the color of [dueColor] until the item has a result.
class TimeChip extends ConsumerWidget {
  const TimeChip({
    required this.value,
    required this.day,
    required this.status,
    super.key,
  });

  final ReminderValue value;
  final DateTime day;
  final ItemStatus status;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final (:time, :reminder) = value;
    return MetaChip(
      MaterialLocalizations.of(context).formatTimeOfDay(
        time,
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      ),
      icon: reminder == Reminder.none ? null : reminder.icon,
      color: switch (status) {
        ItemStatus.pending => dueColor(
          context.colors,
          day.copyWith(hour: time.hour, minute: time.minute),
          widgetRef.watch(nowProvider),
        ),
        _ => null,
      },
    );
  }
}

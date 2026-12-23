import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/notifications/android_notifications.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:material_ui/material_ui.dart';

// With no time yet, the clock opens first, then the dialog with the picked time.
Future<ReminderValue?> showReminderDialog(
  BuildContext context, {
  ReminderValue? initial,
}) async {
  final time =
      initial?.time ??
      await showTimePicker(context: context, initialTime: TimeOfDay.now());
  if (time == null || !context.mounted) return null;
  final value = await showDialog<ReminderValue>(
    context: context,
    builder: (_) => _ReminderDialog((
      time: time,
      reminder: initial?.reminder ?? Reminder.notification,
    )),
  );
  // A reminder needs it, so ask again if it was refused when the app first opened.
  if (value != null && value.reminder != Reminder.none) {
    await androidNotifications?.requestNotificationsPermission();
  }
  return value;
}

class _ReminderDialog extends StatefulWidget {
  const _ReminderDialog(this.initial);

  final ReminderValue initial;

  @override
  State<_ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  late TimeOfDay _time = widget.initial.time;
  late Reminder _reminder = widget.initial.reminder;

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) => DialogFrame(
    title: 'Time',
    onConfirm: () => Navigator.pop(context, (time: _time, reminder: _reminder)),
    child: Padding(
      padding: const EdgeInsets.all(sidePadding),
      child: Column(
        spacing: space24,
        children: [
          _TimeHeader(time: _time, onTap: _pickTime),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: space8,
            children: [
              Text(
                'Reminder',
                style: hintStyle.copyWith(color: context.colors.muted),
              ),
              _TypeCells(
                value: _reminder,
                onChanged: (reminder) => setState(() => _reminder = reminder),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _TimeHeader extends StatelessWidget {
  const _TimeHeader({required this.time, required this.onTap});

  final TimeOfDay time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Text(time.format(context), style: const TextStyle(fontSize: 36)),
  );
}

class _TypeCells extends StatelessWidget {
  const _TypeCells({required this.value, required this.onChanged});

  final Reminder value;
  final ValueChanged<Reminder> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(mediumRadius),
      child: Row(
        children: [
          for (final reminder in Reminder.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: reminder == value,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(reminder),
                  child: AnimatedContainer(
                    duration: fadeDuration,
                    color: reminder == value
                        ? colors.highlightSoft
                        : colors.hairline,
                    padding: const EdgeInsets.symmetric(vertical: space14),
                    child: TweenAnimationBuilder(
                      tween: ColorTween(
                        end: reminder == value
                            ? colors.highlight
                            : colors.muted,
                      ),
                      duration: fadeDuration,
                      builder: (_, tint, _) => Column(
                        spacing: space6,
                        children: [
                          Icon(reminder.icon, size: rowIconSize, color: tint),
                          Text(
                            reminder.label,
                            style: captionStyle.copyWith(color: tint),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

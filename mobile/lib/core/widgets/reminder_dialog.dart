import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/notifications/android_notifications.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/core/widgets/hint_text.dart';
import 'package:nudge/core/widgets/segmented_bar.dart';
import 'package:nudge/core/widgets/tappable.dart';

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
    padding: const EdgeInsets.all(sidePadding),
    child: Column(
      spacing: space24,
      children: [
        _TimeHeader(time: _time, onTap: _pickTime),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: space8,
          children: [
            const HintText('Reminder'),
            SegmentedBar(
              items: [
                for (final reminder in Reminder.values)
                  (value: reminder, label: reminder.label, icon: reminder.icon),
              ],
              selected: _reminder,
              isStacked: true,
              onSelected: (reminder) => setState(() => _reminder = reminder),
            ),
          ],
        ),
      ],
    ),
  );
}

class _TimeHeader extends StatelessWidget {
  const _TimeHeader({required this.time, required this.onTap});

  final TimeOfDay time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    child: Text(time.format(context), style: timeStyle),
  );
}

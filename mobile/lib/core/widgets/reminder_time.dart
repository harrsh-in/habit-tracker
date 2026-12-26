import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/tappable.dart';

// The time of the reminder dialog. A tap opens the clock.
class ReminderTime extends StatelessWidget {
  const ReminderTime({required this.time, required this.onTap, super.key});

  final TimeOfDay time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    child: Text(time.format(context), style: timeStyle),
  );
}

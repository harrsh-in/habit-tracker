import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/snooze_minutes.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/tappable.dart';
import 'package:nudge/features/alarm/alarm_colors.dart';

const _size = 160.0;

// The big circle of an alarm: Snooze, and for how long.
class SnoozeButton extends ConsumerWidget {
  const SnoozeButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final minutes =
        widgetRef.watch(snoozeMinutesProvider).value ?? defaultSnoozeMinutes;
    final color = alarmButtonColors.onHighlight;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Tappable(
          onTap: onTap,
          child: Container(
            width: _size,
            height: _size,
            padding: const EdgeInsets.all(space16),
            decoration: ShapeDecoration(
              color: alarmButtonColors.highlight,
              shape: const CircleBorder(),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(snoozeLabel, style: titleStyle.copyWith(color: color)),
                  Text(
                    snoozeLength(minutes),
                    style: rowStyle.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

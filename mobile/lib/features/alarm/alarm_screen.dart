import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/phone.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/features/alarm/snooze_button.dart';

const _stopHeight = 64.0;
// The space under Stop, as a part of the screen height, so the thumb reaches it and it stays clear of the gesture bar (user choice). A fixed one would not fit a phone held sideways.
const _footShare = 0.07;
// Always this large, whatever the text size of the phone (user choice). More would not fit a small phone, and this screen never scrolls.
const _textScale = 1.5;

// A ringing alarm, also over the lock screen. Back does the same as Stop.
class AlarmScreen extends StatelessWidget {
  const AlarmScreen({required this.notification, super.key});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      minScaleFactor: _textScale,
      maxScaleFactor: _textScale,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (_, _) => pressAlarmButton(stopLabel),
        child: Scaffold(
          body: SafeArea(
            minimum: const EdgeInsets.all(sidePadding),
            child: Column(
              spacing: space16,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: space24),
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          TimeOfDay.fromDateTime(notification.time)
                              .format(context),
                          style: displayStyle,
                        ),
                      ),
                      Text(
                        notification.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: headingStyle.copyWith(
                          color: context.colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    // The circle shrinks when the phone is held sideways.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SnoozeButton(
                        onTap: () => pressAlarmButton(snoozeLabel),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.heightOf(context) * _footShare,
                  ),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(_stopHeight),
                      backgroundColor: context.colors.failedSolid,
                      foregroundColor: context.colors.onHighlight,
                      textStyle: titleStyle,
                    ),
                    onPressed: withHaptic(() => pressAlarmButton(stopLabel)),
                    child: const Text(stopLabel),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

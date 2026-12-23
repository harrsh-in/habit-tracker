import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/notifications/app_notification.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/snooze_minutes.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/tappable.dart';

const _snoozeCircleSize = 160.0;
const _stopHeight = 64.0;
// Always this large, whatever the text size of the phone (user choice). More would not fit a small phone, and this screen never scrolls.
const _textScale = 1.5;
// Both buttons keep the deep shades of the light theme in dark too, as the dark theme ones look pale when they fill a large shape.
const _buttonColors = AppColors.light;

// A ringing alarm, also over the lock screen. It closes with the snooze action, or with nothing for Stop and back.
class AlarmScreen extends ConsumerWidget {
  const AlarmScreen({required this.notification, super.key});

  final AppNotification notification;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final minutes =
        widgetRef.watch(snoozeMinutesProvider).value ?? defaultSnoozeMinutes;
    return MediaQuery.withClampedTextScaling(
      minScaleFactor: _textScale,
      maxScaleFactor: _textScale,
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
                      style: headingStyle.copyWith(color: context.colors.muted),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  // The circle shrinks when the phone is held sideways.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: MergeSemantics(
                      child: Semantics(
                        button: true,
                        child: Tappable(
                          onTap: () => Navigator.pop(context, snoozeAction),
                          child: Container(
                            width: _snoozeCircleSize,
                            height: _snoozeCircleSize,
                            padding: const EdgeInsets.all(space16),
                            decoration: ShapeDecoration(
                              color: _buttonColors.highlight,
                              shape: const CircleBorder(),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                children: [
                                  Text(
                                    snoozeLabel,
                                    style: titleStyle.copyWith(
                                      color: _buttonColors.onHighlight,
                                    ),
                                  ),
                                  Text(
                                    snoozeLength(minutes),
                                    style: rowStyle.copyWith(
                                      color: _buttonColors.onHighlight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: space8),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(_stopHeight),
                    backgroundColor: _buttonColors.failed,
                    foregroundColor: _buttonColors.onHighlight,
                    textStyle: titleStyle,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(largeRadius),
                    ),
                  ),
                  onPressed: withHaptic(() => Navigator.pop(context)),
                  child: const Text(stopLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

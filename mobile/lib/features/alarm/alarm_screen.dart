import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/notifications/app_notification.dart';
import 'package:habit_tracker/core/notifications/notification_channel.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/category_icon.dart';
import 'package:material_ui/material_ui.dart';

// A ringing alarm, also over the lock screen. It closes with the chosen button, or with nothing for Stop and back.
class AlarmScreen extends StatelessWidget {
  const AlarmScreen({required this.notification, super.key});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(sidePadding),
        child: Column(
          spacing: space12,
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    spacing: space16,
                    children: [
                      Text(
                        TimeOfDay.fromDateTime(notification.time)
                            .format(context),
                        style: displayStyle,
                      ),
                      Text(
                        notification.title,
                        textAlign: TextAlign.center,
                        style: titleStyle,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: space8,
                        children: [
                          CategoryIcon(notification.body),
                          Text(notification.body, style: rowStyle),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (notification.canMarkDone)
              FilledButton(
                onPressed: () => Navigator.pop(context, markDoneAction),
                child: const Text(markDoneLabel),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context, snoozeAction),
              child: const Text(snoozeLabel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Stop',
                style: TextStyle(color: context.colors.muted),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

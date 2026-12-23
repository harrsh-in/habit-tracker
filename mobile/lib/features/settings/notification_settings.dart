import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/notifications/android_notifications.dart';
import 'package:habit_tracker/core/notifications/notification_channel.dart';
import 'package:habit_tracker/core/notifications/overview_time.dart';
import 'package:habit_tracker/core/notifications/snooze_minutes.dart';
import 'package:habit_tracker/core/save_or_tell.dart';
import 'package:habit_tracker/core/widgets/dropdown.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:habit_tracker/features/settings/channel_row.dart';
import 'package:material_ui/material_ui.dart';

// Sound and vibration of each reminder type are on Android's own pages. Snooze and the overview time are ours.
class NotificationSettings extends ConsumerWidget {
  const NotificationSettings({super.key});

  Future<void> _pickOverviewTime(
    BuildContext context,
    WidgetRef widgetRef,
    TimeOfDay? current,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current ?? defaultOverviewTime,
    );
    if (picked == null || !context.mounted) return;
    if (await _saveOverviewTime(context, widgetRef, picked)) {
      await androidNotifications?.requestNotificationsPermission();
    }
  }

  Future<bool> _saveOverviewTime(
    BuildContext context,
    WidgetRef widgetRef,
    TimeOfDay? time,
  ) => saveOrTell(
    ScaffoldMessenger.of(context),
    () => widgetRef.read(overviewTimeProvider.notifier).choose(time),
  );

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final overviewTime = widgetRef.watch(overviewTimeProvider).value;
    return Column(
      children: [
        const ChannelRow(
          channel: NotificationChannel.notification,
          icon: Icons.notifications_outlined,
        ),
        const ChannelRow(channel: NotificationChannel.alarm, icon: Icons.alarm),
        Dropdown<int>(
          title: snoozeLabel,
          icon: Icons.snooze,
          inset: 0,
          value:
              widgetRef.watch(snoozeMinutesProvider).value ??
              defaultSnoozeMinutes,
          values: snoozeOptions,
          label: (minutes) => '$minutes minutes',
          onChanged: (minutes) => saveOrTell(
            ScaffoldMessenger.of(context),
            () =>
                widgetRef.read(snoozeMinutesProvider.notifier).choose(minutes),
          ),
        ),
        FieldRow(
          label: NotificationChannel.overview.label,
          icon: Icons.wb_sunny_outlined,
          inset: 0,
          value: overviewTime?.format(context),
          onTap: () => _pickOverviewTime(context, widgetRef, overviewTime),
          onClear: () => _saveOverviewTime(context, widgetRef, null),
        ),
      ],
    );
  }
}

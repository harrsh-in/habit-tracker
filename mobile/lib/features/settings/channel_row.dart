import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/notifications/notification_access.dart';
import 'package:nudge/core/notifications/notification_channel.dart';
import 'package:nudge/core/notifications/phone.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/settings/switch_row.dart';

// A reminder type with a toggle that shows whether Android lets it through. Only Android can change that: a tap asks for the permission while it is missing, and else opens the Android page of [channel].
class ChannelRow extends ConsumerWidget {
  const ChannelRow({required this.channel, required this.icon, super.key});

  final NotificationChannel channel;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    // Null until Android has answered.
    final access = widgetRef.watch(notificationAccessProvider).value;
    final isAllowed = access?.isAllowed ?? true;

    Future<void> change() async {
      if (isAllowed) {
        logEvent(UsageEvent.channelSettingsOpened, {'channel': channel.name});
        return openChannelSettings(channel);
      }
      await askAgain();
      if (context.mounted) widgetRef.invalidate(notificationAccessProvider);
    }

    return SwitchRow(
      label: channel.label,
      icon: icon,
      value:
          isAllowed &&
          !(access?.blockedIds.contains(channel.channelId) ?? false),
      onTap: change,
    );
  }
}

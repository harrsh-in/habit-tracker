import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/notifications/notification_access.dart';
import 'package:habit_tracker/core/notifications/notification_channel.dart';
import 'package:habit_tracker/core/notifications/phone.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:material_ui/material_ui.dart';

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
      if (isAllowed) return openChannelSettings(channel);
      await askAgain();
      if (context.mounted) widgetRef.invalidate(notificationAccessProvider);
    }

    return FieldRow(
      label: channel.label,
      icon: icon,
      inset: 0,
      trailing: Switch(
        value: isAllowed && !(access?.blockedIds.contains(channel.id) ?? false),
        padding: EdgeInsets.zero,
        // No tap highlight (user rule).
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        onChanged: (_) => change(),
      ),
      onTap: change,
    );
  }
}

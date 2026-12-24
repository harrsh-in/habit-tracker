import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/widgets/field_row.dart';
import 'package:nudge/features/settings/app_version.dart';
import 'package:nudge/features/settings/link_row.dart';
import 'package:nudge/features/settings/send_feedback.dart';

class AboutSettings extends ConsumerWidget {
  const AboutSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final version = widgetRef.watch(appVersionProvider).value ?? '';
    return Column(
      children: [
        LinkRow(
          label: 'Send feedback',
          icon: emailIcon,
          onTap: () => sendFeedback(ScaffoldMessenger.of(context), version),
        ),
        FieldRow(
          label: 'Version',
          icon: Icons.info_outline,
          inset: 0,
          value: version,
          valueColor: context.colors.muted,
          onTap: null,
        ),
      ],
    );
  }
}

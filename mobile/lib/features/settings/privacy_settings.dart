import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/privacy_policy.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/widgets/field_row.dart';
import 'package:nudge/features/settings/switch_row.dart';

class PrivacySettings extends ConsumerWidget {
  const PrivacySettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final isGranted = widgetRef.watch(consentProvider) == Consent.granted;
    return Column(
      children: [
        SwitchRow(
          label: 'Share usage & crash data',
          icon: Icons.bar_chart,
          value: isGranted,
          onTap: () => saveOrTell(
            ScaffoldMessenger.of(context),
            () => widgetRef
                .read(consentProvider.notifier)
                .setConsent(isGranted: !isGranted),
          ),
        ),
        FieldRow(
          label: privacyPolicyLabel,
          icon: Icons.policy_outlined,
          inset: 0,
          trailing: Icon(
            Icons.open_in_new,
            size: smallIconSize,
            color: context.colors.muted,
          ),
          onTap: openPrivacyPolicy,
        ),
      ],
    );
  }
}

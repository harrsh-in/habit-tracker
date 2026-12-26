import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/privacy_policy.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/usage_data/consent_provider.dart';
import 'package:nudge/core/usage_data/save_consent.dart';
import 'package:nudge/features/settings/link_row.dart';
import 'package:nudge/features/settings/switch_row.dart';

class PrivacySettings extends ConsumerWidget {
  const PrivacySettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final isGranted = widgetRef.watch(consentProvider) == Consent.granted;
    return Column(
      children: [
        SwitchRow(
          label: usageDataLabel,
          icon: Icons.bar_chart,
          value: isGranted,
          onTap: () => saveConsent(
            ScaffoldMessenger.of(context),
            widgetRef.read(consentProvider.notifier),
            isGranted: !isGranted,
          ),
        ),
        LinkRow(
          label: privacyPolicyLabel,
          icon: Icons.policy_outlined,
          onTap: () => openPrivacyPolicy(ScaffoldMessenger.of(context)),
        ),
      ],
    );
  }
}

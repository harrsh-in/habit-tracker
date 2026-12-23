import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/privacy_policy.dart';
import 'package:habit_tracker/core/save_or_tell.dart';
import 'package:habit_tracker/core/usage_data/consent.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:habit_tracker/features/settings/switch_row.dart';
import 'package:material_ui/material_ui.dart';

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

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_name.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/privacy_policy.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/features/consent/consent_answers.dart';

const _collected = [
  (
    Icons.bar_chart,
    'Screens and features you use, and how many items you have',
  ),
  (Icons.bug_report_outlined, 'Crash reports and a log of what the app does'),
  (
    Icons.phone_android_outlined,
    'Phone model, Android version, country, city and a random ID of this install',
  ),
];

// Asks for the usage data. Returns true for "Allow".
class ConsentDialog extends StatelessWidget {
  const ConsentDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DialogFrame(
      title: 'Help improve $appName?',
      footer: const ConsentAnswers(),
      child: Padding(
        padding: const EdgeInsets.all(sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: space12,
          children: [
            const Text(
              'If you allow it, the app sends this to PostHog, stored in the European Union, to find problems and improve the app:',
              style: rowStyle,
            ),
            for (final (icon, text) in _collected)
              Row(
                spacing: space12,
                children: [
                  Icon(icon, size: rowIconSize, color: colors.muted),
                  Expanded(child: Text(text, style: rowStyle)),
                ],
              ),
            const Text(
              'Your titles, notes and categories are never sent. There is no ad tracking.',
              style: rowStyle,
            ),
            Text(
              'You can change this anytime in Settings.',
              style: hintStyle.copyWith(color: colors.muted),
            ),
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: withHaptic(
                () => openPrivacyPolicy(ScaffoldMessenger.of(context)),
              ),
              child: const Text(privacyPolicyLabel),
            ),
          ],
        ),
      ),
    );
  }
}

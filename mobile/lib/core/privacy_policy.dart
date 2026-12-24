import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/open_link.dart';
import 'package:nudge/core/usage_data/collection.dart';

const privacyPolicyLabel = 'Privacy policy';

// Made by GitHub Pages from docs/privacy-policy.md.
final _address = Uri.https('harrsh-in.github.io', '/nudge/privacy-policy.html');

Future<void> openPrivacyPolicy(ScaffoldMessengerState messenger) {
  logEvent('privacy_policy_opened');
  return openLink(
    messenger,
    _address,
    failedMessage: 'No browser found. The policy is at $_address.',
  );
}

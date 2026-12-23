import 'package:habit_tracker/core/usage_data/collection.dart';
import 'package:url_launcher/url_launcher.dart';

const privacyPolicyLabel = 'Privacy policy';

// Made by GitHub Pages from docs/privacy-policy.md.
final _address = Uri.https(
  'harrsh-in.github.io',
  '/habit-tracker/privacy-policy.html',
);

Future<void> openPrivacyPolicy() {
  logEvent('privacy_policy_opened');
  return launchUrl(_address, mode: LaunchMode.externalApplication);
}

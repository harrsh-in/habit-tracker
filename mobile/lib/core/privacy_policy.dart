import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/open_link.dart';
import 'package:nudge/core/usage_data/collection.dart';

const privacyPolicyLabel = 'Privacy policy';

// The page web/public/privacy.html.
final _address = Uri.https('nudge.harrsh.com', '/privacy');

Future<void> openPrivacyPolicy(ScaffoldMessengerState messenger) {
  logEvent(UsageEvent.privacyPolicyOpened);
  return openLink(
    messenger,
    _address,
    failedMessage: 'No browser found. The policy is at $_address.',
  );
}

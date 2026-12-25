import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_name.dart';
import 'package:nudge/core/open_link.dart';
import 'package:nudge/core/usage_data/collection.dart';

// The same as in web/public/privacy.html.
const _address = 'dev@harrsh.com';

// Opens the email app with a new message. The subject holds the [version], as an answer often depends on it.
Future<void> sendFeedback(ScaffoldMessengerState messenger, String version) {
  logEvent(UsageEvent.feedbackOpened);
  return openLink(
    messenger,
    Uri(
      scheme: 'mailto',
      path: _address,
      query: 'subject=${Uri.encodeComponent('$appName $version feedback')}',
    ),
    failedMessage: 'No email app found. Write to $_address.',
  );
}

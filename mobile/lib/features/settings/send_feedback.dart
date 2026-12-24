import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_name.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:url_launcher/url_launcher.dart';

// The same as in docs/privacy-policy.md.
const _address = 'dev@harrsh.com';

// Opens the email app with a new message. The subject holds the [version], as an answer often depends on it.
Future<void> sendFeedback(
  ScaffoldMessengerState messenger,
  String version,
) async {
  logEvent('feedback_opened');
  final message = Uri(
    scheme: 'mailto',
    path: _address,
    query: 'subject=${Uri.encodeComponent('$appName $version feedback')}',
  );
  try {
    if (await launchUrl(message)) return;
  } on PlatformException {
    // Android throws when no app takes the message.
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('No email app found. Write to $_address.')),
    );
}

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/usage_data/consent_provider.dart';

// Saves the answer. A no gets one message that says where the switch is (user choice), never a question: taking consent back must be as easy as giving it (GDPR article 7).
Future<void> saveConsent(
  ScaffoldMessengerState messenger,
  ConsentNotifier notifier, {
  required bool isGranted,
}) async {
  if (!await saveOrTell(
    messenger,
    () => notifier.setConsent(isGranted: isGranted),
  )) {
    return;
  }
  // Also after a yes, as the message of an earlier no would be wrong by then.
  messenger.hideCurrentSnackBar();
  if (isGranted) return;
  messenger.showSnackBar(
    const SnackBar(
      // Twice the default, as the text is long.
      duration: Duration(seconds: 8),
      content: Text(
        'Sharing is off. If you want to help improve the app later, turn on "$usageDataLabel" in Settings > Privacy.',
      ),
    ),
  );
}

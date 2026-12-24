import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/usage_data/consent.dart';

// Applies the saved consent to Firebase, which is off in AndroidManifest.xml until then. Called after `runApp`, so it does not slow the launch down. The consent is read last, as the user can change it in Settings while Firebase starts.
Future<void> startUsageData() async {
  try {
    await Firebase.initializeApp();
    await setCollecting(isOn: await readConsent() == Consent.granted);
  } on Exception {
    // A build without google-services.json. The app works the same without Firebase.
    return;
  }
  final showError = FlutterError.onError;
  FlutterError.onError = (details) {
    showError?.call(details);
    reportError(details.exception, details.stack, isFatal: true);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reportError(error, stack, isFatal: true);
    // Not handled, so Flutter still writes it to the Android log.
    return false;
  };
}

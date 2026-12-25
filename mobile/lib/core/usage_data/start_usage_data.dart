import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/usage_data/consent.dart';

// Applies the saved consent. Called after `runApp`, so it does not slow the launch down.
Future<void> startUsageData() async =>
    setCollecting(isOn: await readConsent() == Consent.granted);

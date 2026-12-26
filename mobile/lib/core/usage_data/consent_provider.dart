import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConsentNotifier extends Notifier<Consent> {
  ConsentNotifier([this._saved = Consent.notAsked]);

  final Consent _saved;

  @override
  Consent build() => _saved;

  Future<void> setConsent({required bool isGranted}) async {
    final consent = isGranted ? Consent.granted : Consent.denied;
    await SharedPreferencesAsync().setStringList(consentKey, [
      consent.name,
      '$policyVersion',
      clock.now().toUtc().toIso8601String(),
    ]);
    state = consent;
    await setCollecting(isOn: isGranted);
    if (isGranted) logEvent(UsageEvent.usageSharingEnabled);
  }
}

final consentProvider = NotifierProvider<ConsentNotifier, Consent>(
  ConsentNotifier.new,
);

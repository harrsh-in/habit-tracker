import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The version of web/public/privacy.html the user answers to. Raise it when the policy covers something new: the app then stops sending and asks everyone again.
const policyVersion = 2;

const usageDataLabel = 'Share usage & crash data';

// Holds the answer, the version of the policy and the time of the answer. One value, so they always belong together (GDPR asks for a proof of the consent).
const _key = 'usage_data_answer';

// Whether the user lets the app send usage data. Stored by name.
enum Consent { notAsked, granted, denied }

Future<Consent> readConsent() async {
  try {
    if (await SharedPreferencesAsync().getStringList(_key)
        case [final answer, final version, _]
        when version == '$policyVersion') {
      return Consent.values.asNameMap()[answer] ?? Consent.notAsked;
    }
  } on Exception {
    // Runs before the first frame, so it must not keep the app from opening. Not asked means nothing is sent.
  }
  return Consent.notAsked;
}

class ConsentNotifier extends Notifier<Consent> {
  ConsentNotifier([this._saved = Consent.notAsked]);

  final Consent _saved;

  @override
  Consent build() => _saved;

  Future<void> setConsent({required bool isGranted}) async {
    // First of all, so a crash from before the consent is never sent.
    if (isGranted && state != Consent.granted) await deleteUnsentReports();
    final consent = isGranted ? Consent.granted : Consent.denied;
    await SharedPreferencesAsync().setStringList(_key, [
      consent.name,
      '$policyVersion',
      clock.now().toUtc().toIso8601String(),
    ]);
    state = consent;
    await setCollecting(isOn: isGranted);
  }
}

final consentProvider = NotifierProvider<ConsentNotifier, Consent>(
  ConsentNotifier.new,
);

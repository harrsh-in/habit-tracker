import 'package:shared_preferences/shared_preferences.dart';

// The version of web/public/privacy.html the user answers to. Raise it when the policy covers something new: the app then stops sending and asks everyone again.
const policyVersion = 4;

const usageDataLabel = 'Share usage & crash data';

// Holds the answer, the version of the policy and the time of the answer. One value, so they always belong together (GDPR asks for a proof of the consent).
const consentKey = 'usage_data_answer';

// Whether the user lets the app send usage data. Stored by name.
enum Consent { notAsked, granted, denied }

Future<Consent> readConsent() async {
  try {
    if (await SharedPreferencesAsync().getStringList(consentKey)
        case [final answer, final version, _]
        when version == '$policyVersion') {
      return Consent.values.asNameMap()[answer] ?? Consent.notAsked;
    }
  } on Exception {
    // Runs before the first frame, so it must not keep the app from opening. Not asked means nothing is sent.
  }
  return Consent.notAsked;
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/core/usage_data/consent_provider.dart';
import 'package:nudge/core/usage_data/save_consent.dart';
import 'package:nudge/features/consent/consent_dialog.dart';

// Asks once whether the app may send usage data. Closing the question without an answer is a no.
Future<void> askConsent(ProviderContainer container) async {
  if (container.read(consentProvider) != Consent.notAsked) return;
  final context = container
      .read(routerProvider)
      .routerDelegate
      .navigatorKey
      .currentContext;
  if (context == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final isGranted =
      await showDialog<bool>(
        context: context,
        builder: (_) => const ConsentDialog(),
      ) ??
      false;
  await saveConsent(
    messenger,
    container.read(consentProvider.notifier),
    isGranted: isGranted,
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_route.dart';
import 'package:habit_tracker/core/router.dart';
import 'package:habit_tracker/core/save_or_tell.dart';
import 'package:habit_tracker/core/usage_data/consent.dart';
import 'package:habit_tracker/features/consent/consent_dialog.dart';
import 'package:material_ui/material_ui.dart';

// Asks once whether the app may send usage data. Closing the question without an answer is a no. Over an alarm it waits for the next launch.
Future<void> askConsent(ProviderContainer container) async {
  if (container.read(consentProvider) != Consent.notAsked) return;
  final router = container.read(routerProvider);
  final context = router.routerDelegate.navigatorKey.currentContext;
  if (context == null ||
      !context.mounted ||
      router.state.name == AppRoute.alarm.name) {
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final isGranted = await showDialog<bool>(
    context: context,
    builder: (_) => const ConsentDialog(),
  );
  await saveOrTell(
    messenger,
    () => container
        .read(consentProvider.notifier)
        .setConsent(isGranted: isGranted ?? false),
  );
}

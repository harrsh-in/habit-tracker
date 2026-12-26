import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_name.dart';
import 'package:nudge/core/open_link.dart';
import 'package:nudge/core/pro/store.dart';

const manageSubscriptionLabel = 'Manage or cancel';

// The page of Google Play where a subscription is changed or canceled.
final _address = Uri.https('play.google.com', '/store/account/subscriptions', {
  'sku': subscriptionId,
  'package': applicationId,
});

Future<void> openSubscriptionPage(ScaffoldMessengerState messenger) => openLink(
  messenger,
  _address,
  failedMessage: 'No browser found. The page is at $_address.',
);

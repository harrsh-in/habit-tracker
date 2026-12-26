import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_api.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/usage_data/collection.dart';

// [removeData] takes the data of the account off the phone. Works offline too: the server then ends the login on its own after 30 days.
Future<void> logOut(
  WidgetRef widgetRef,
  Account account,
  Future<void> Function(AppDatabase database) removeData,
) async {
  // Read first: the widget can be gone once nobody is logged in.
  final api = widgetRef.read(authApiProvider);
  final database = widgetRef.read(databaseProvider);
  // First the login, or a sync would bring the data back.
  await widgetRef.read(accountProvider.notifier).leave();
  await removeData(database);
  logEvent(UsageEvent.loggedOut);
  api.logOut(account).ignore();
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/sync/phone_data.dart';

// The server has blocked the account [userId]: the phone logs out of it and erases its data, unsent changes included (user choice). Data of another account, or of none, stays.
Future<void> eraseBlockedAccount(Ref providerRef, String userId) async {
  // First the login, or a sync would bring the data back.
  if (providerRef.read(accountProvider).value?.userId == userId) {
    await providerRef.read(accountProvider.notifier).leave();
  }
  final database = providerRef.read(databaseProvider);
  if (await dataOwner(database) == userId) await eraseData(database);
}

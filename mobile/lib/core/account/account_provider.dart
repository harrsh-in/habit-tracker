import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/secure_storage.dart';
import 'package:nudge/core/sync/phone_data.dart';

const _key = 'account';

// Null when nobody is logged in.
class AccountNotifier extends AsyncNotifier<Account?> {
  @override
  Future<Account?> build() async => switch (await secureStorage.read(
    key: _key,
  )) {
    final saved? => Account.fromJson(jsonDecode(saved) as Map<String, Object?>),
    null => null,
  };

  Future<void> save(Account account) async {
    await secureStorage.write(key: _key, value: jsonEncode(account));
    state = AsyncData(account);
  }

  // Done once the last [renew] is, also when that failed. Null before the first one.
  Future<void>? renewal;

  // Saves the login that [request] brings in place of this one, such as with a new password. The server ends the old one before the answer is here, so [end] waits for it.
  Future<void> renew(Future<Account> request) {
    final saved = request.then(save);
    renewal = saved.catchError((_) {});
    return saved;
  }

  // For a login the server ends on its own, such as after a new password on another phone. Pro stays, as the same account comes back. False when [refused] is not the login any more, as a new one took its place: then nothing is lost.
  Future<bool> end(Account refused) async {
    await renewal;
    final account = state.value;
    if (account == null) return true;
    if (account.token != refused.token) return false;
    // First the login, or a sync would bring the data back.
    await _forget();
    await eraseEndedLogin(ref.read(databaseProvider), account.userId);
    return true;
  }

  // For a login that the user gives up, by a logout or a deleted account, or that the server blocks: Pro goes with it.
  Future<void> leave() async {
    await _forget();
    await ref.read(entitlementProvider.notifier).clear();
  }

  Future<void> _forget() async {
    await secureStorage.delete(key: _key);
    state = const AsyncData(null);
  }
}

final accountProvider = AsyncNotifierProvider<AccountNotifier, Account?>(
  AccountNotifier.new,
);

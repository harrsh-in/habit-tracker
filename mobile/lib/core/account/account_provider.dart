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

  // For a login the server ends on its own, such as after a new password on another phone. Pro stays, as the same account comes back.
  Future<void> end() async {
    final account = state.value;
    // First the login, or a sync would bring the data back.
    await _forget();
    if (account != null) {
      await eraseEndedLogin(ref.read(databaseProvider), account.userId);
    }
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

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/secure_storage.dart';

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

  Future<void> clear() async {
    await secureStorage.delete(key: _key);
    state = const AsyncData(null);
  }

  // For a login that the user gives up, by a logout or a deleted account, or that the server blocks: Pro goes with it. When the server only ends the login, [clear] keeps Pro, as the same account comes back.
  Future<void> leave() async {
    await clear();
    await ref.read(entitlementProvider.notifier).clear();
  }
}

final accountProvider = AsyncNotifierProvider<AccountNotifier, Account?>(
  AccountNotifier.new,
);

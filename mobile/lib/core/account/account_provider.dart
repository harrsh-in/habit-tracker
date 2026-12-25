import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/account/account.dart';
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
}

final accountProvider = AsyncNotifierProvider<AccountNotifier, Account?>(
  AccountNotifier.new,
);

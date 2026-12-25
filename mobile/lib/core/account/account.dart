import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/secure_storage.dart';

const _key = 'account';

// Who is logged in on this phone.
class Account {
  Account.fromJson(Map<String, Object?> json)
    : userId = json['id'] as String,
      name = json['name'] as String,
      email = json['email'] as String,
      token = json['token'] as String;

  final String userId;
  final String name;
  final String email;
  // Proves the login to the server. Never log or show it.
  final String token;

  Account copyWith({String? name, String? email, String? token}) =>
      Account.fromJson({
        ...toJson(),
        'name': ?name,
        'email': ?email,
        'token': ?token,
      });

  Map<String, String> get headers => {'authorization': 'Bearer $token'};

  Map<String, Object?> toJson() => {
    'id': userId,
    'name': name,
    'email': email,
    'token': token,
  };
}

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

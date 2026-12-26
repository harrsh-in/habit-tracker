import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/api_client.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/account/play_integrity.dart';
import 'package:nudge/core/account/send_request.dart';

const _tokenHeader = 'set-auth-token';

final authApiProvider = Provider(
  (providerRef) => AuthApi(
    providerRef.watch(apiClientProvider),
    providerRef.watch(playIntegrityProvider),
  ),
);

// The account paths of the API. Each call throws an [AuthFailure] when it does not work. A `check` is the token of the security check, which every path without a login needs and which works once. With `acceptsLeak` the server takes a password that is known from a data leak.
class AuthApi {
  const AuthApi(this._client, this._integrity);

  final Client _client;
  final PlayIntegrity _integrity;

  // The server then sends a code to [email].
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String check,
    bool acceptsLeak = false,
  }) => _post(
    '/sign-up/email',
    {'name': name, 'email': email, 'password': password},
    check: check,
    acceptsLeak: acceptsLeak,
  );

  Future<Account> logIn({
    required String email,
    required String password,
    required String check,
  }) async => _account(
    await _post('/sign-in/email', {
      'email': email,
      'password': password,
    }, check: check),
  );

  // Logs in too.
  Future<Account> verifyEmail({
    required String email,
    required String code,
    required String check,
  }) async => _account(
    await _post('/email-otp/verify-email', {
      'email': email,
      'otp': code,
    }, check: check),
  );

  Future<void> sendVerifyCode({required String email, required String check}) =>
      _post('/email-otp/send-verification-otp', {
        'email': email,
        'type': 'email-verification',
      }, check: check);

  Future<void> sendResetCode({required String email, required String check}) =>
      _post('/email-otp/request-password-reset', {
        'email': email,
      }, check: check);

  // Logs out every phone of the account.
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
    required String check,
    bool acceptsLeak = false,
  }) => _post(
    '/email-otp/reset-password',
    {'email': email, 'otp': code, 'password': password},
    check: check,
    acceptsLeak: acceptsLeak,
  );

  Future<void> logOut(Account account) =>
      _post('/sign-out', const {}, account: account);

  Future<void> changeName(Account account, String name) =>
      _post('/update-user', {'name': name}, account: account);

  // The server then sends a code to [newEmail].
  Future<void> sendNewEmailCode(
    Account account, {
    required String newEmail,
    required String check,
  }) => _post(
    '/email-otp/request-email-change',
    {'newEmail': newEmail},
    account: account,
    check: check,
  );

  Future<void> changeEmail(
    Account account, {
    required String newEmail,
    required String code,
    required String check,
  }) => _post(
    '/email-otp/change-email',
    {'newEmail': newEmail, 'otp': code},
    account: account,
    check: check,
  );

  // Logs out every other phone, and returns the account with its new token.
  Future<Account> changePassword(
    Account account, {
    required String current,
    required String password,
    bool acceptsLeak = false,
  }) async {
    final response = await _post(
      '/change-password',
      {
        'currentPassword': current,
        'newPassword': password,
        'revokeOtherSessions': true,
      },
      account: account,
      acceptsLeak: acceptsLeak,
    );
    return account.copyWith(token: response.headers[_tokenHeader]);
  }

  // The server erases the account and its logins for good.
  Future<void> deleteAccount(Account account, {required String password}) =>
      _post('/delete-user', {'password': password}, account: account);

  Future<Response> _post(
    String path,
    Map<String, Object> body, {
    String? check,
    Account? account,
    bool acceptsLeak = false,
  }) => sendRequest('/api/auth$path', (url) async {
    final content = jsonEncode(body);
    // The paths with a check are the ones where the server also wants a proof of the app.
    final proof = check == null
        ? null
        : await _integrity.token('${url.path}\n$content');
    return _client.post(
      url,
      headers: {
        ...jsonHeader,
        'x-captcha-response': ?check,
        'x-integrity-token': ?proof,
        if (acceptsLeak) 'x-accept-leaked-password': 'true',
        ...?account?.headers,
      },
      body: content,
    );
  });

  Account _account(Response response) =>
      switch ((jsonDecode(response.body), response.headers[_tokenHeader])) {
        ({'user': final Map<String, Object?> user}, final token?) =>
          Account.fromJson({...user, 'token': token}),
        ({'token': null}, _) => throw AuthFailure.alreadyVerified,
        _ => throw AuthFailure.server,
      };
}

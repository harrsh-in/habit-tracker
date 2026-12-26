import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_api.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/account/play_integrity.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/is_on_top.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/tell.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/account/confirm_leaked_password.dart';
import 'package:nudge/features/account/submit_button.dart';

// Sends the requests of an account page or dialog, and keeps what its button shows.
mixin AccountRequest<Page extends ConsumerStatefulWidget>
    on ConsumerState<Page> {
  var isSending = false;
  String? error;
  // The fields show their problems only after a try to send them.
  var _showsProblems = false;
  // The token of the passed security check. It works once.
  String? _token;
  Timer? _tokenTimer;
  // A request that waits for the check, such as after Done on the keyboard.
  VoidCallback? _waiting;
  // A page on its way out keeps its turning button, or it would start a new check.
  var _isLeaving = false;
  final _controllers = <TextEditingController>[];

  @override
  void dispose() {
    _tokenTimer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // Runs [action], or shows the problems when there are any.
  void submit(List<String?> problems, VoidCallback action) {
    setState(() => _showsProblems = problems.any((problem) => problem != null));
    if (!_showsProblems) action();
  }

  List<String?> shown(List<String?> problems) =>
      _showsProblems ? problems : List.filled(problems.length, null);

  // Follows the typing. A waiting request is dropped, or it would send a value that is only half typed.
  void edited() => setState(() => _waiting = null);

  // The controller of a field, disposed with the page.
  TextEditingController newController([String? text]) {
    final controller = TextEditingController(text: text);
    _controllers.add(controller);
    return controller;
  }

  // For `SubmitButton`, on the paths behind the security check: it takes the token until the page has one.
  SendState get sendState => (
    isSending: isSending,
    error: error,
    onToken: _token == null ? _takeToken : null,
  );

  void _takeToken(String token) {
    setState(() => _token = token);
    // A request with this check also needs a proof from Google Play.
    ref.read(playIntegrityProvider).prepare().ignore();
    _tokenTimer?.cancel();
    _tokenTimer = Timer(checkLifetime, () => setState(() => _token = null));
    final waiting = _waiting;
    _waiting = null;
    waiting?.call();
  }

  bool get _isOnTop => mounted && isOnTop(context);

  // Lets a password manager offer to save what was typed.
  void savePassword() => TextInput.finishAutofillContext();

  // For the paths behind the security check: runs [request] with its token, once there is one.
  Future<void> sendChecked(
    Future<void> Function(AuthApi api, String check) request, {
    VoidCallback? onLeakAccepted,
  }) async {
    final token = _token;
    if (token == null) {
      _waiting = () => sendChecked(request, onLeakAccepted: onLeakAccepted);
      return;
    }
    _token = null;
    _tokenTimer?.cancel();
    await send((api) async {
      await request(api, token);
      savePassword();
    }, onLeakAccepted: onLeakAccepted);
  }

  // The page can be closed before the answer comes, so [request] takes what it needs from `ref` and `context` beforehand. [onLeakAccepted] sends it again when the user keeps a leaked password.
  Future<void> send(
    Future<void> Function(AuthApi api) request, {
    VoidCallback? onLeakAccepted,
  }) async {
    final notifier = ref.read(accountProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final account = ref.read(accountProvider).value;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      isSending = true;
      error = null;
    });
    try {
      await request(ref.read(authApiProvider));
    } on AuthFailure catch (failure) {
      error = failure.message;
      // The server has ended the login, such as after a new password on another phone, or has blocked the account.
      if (account != null &&
          (failure == AuthFailure.loggedOut ||
              failure == AuthFailure.blocked)) {
        closeToStart();
        var isEnded = false;
        await saveOrTell(
          messenger,
          () async => isEnded = await notifier.end(account),
        );
        if (isEnded) tell(messenger, failure.message);
      }
    } on Exception catch (exception, stack) {
      reportError(exception, stack);
      error = saveFailedMessage;
    } finally {
      if (mounted && !_isLeaving) setState(() => isSending = false);
    }
    if (!mounted ||
        onLeakAccepted == null ||
        error != AuthFailure.leakedPassword.message) {
      return;
    }
    if (!_isOnTop) return;
    final isKept = await confirmLeakedPassword(context);
    logEvent(UsageEvent.leakedPasswordAnswered, {'is_kept': isKept});
    if (isKept && mounted) onLeakAccepted();
  }

  // Every step before the login is done with, so all of its pages close. A paywall below them stays for a payment that is still to come.
  void closeToStart() {
    if (!_isOnTop) return;
    _isLeaving = true;
    final isPro = ref.read(isProProvider);
    Navigator.popUntil(
      context,
      (route) =>
          route.isFirst ||
          !isPro && route.settings.name == AppRoute.paywall.name,
    );
  }

  // Back leads to the log in page, also after a sign-up, as the account exists by then.
  void openVerifyEmail(String email, {bool replacesPage = false}) {
    if (!_isOnTop) return;
    const page = AppRoute.verifyEmail;
    if (replacesPage) {
      _isLeaving = true;
      context
        ..pushReplacementNamed(AppRoute.logIn.name)
        ..pushNamed(page.name, extra: email);
    } else {
      context.pushNamed(page.name, extra: email);
    }
  }

  void close() {
    if (!_isOnTop) return;
    _isLeaving = true;
    Navigator.pop(context);
  }
}

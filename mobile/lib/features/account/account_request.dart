import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/auth_api.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/tell.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/account/turnstile_sheet.dart';

// Sends the requests of an account page or dialog, and keeps what its button shows.
mixin AccountRequest<Page extends ConsumerStatefulWidget>
    on ConsumerState<Page> {
  var isSending = false;
  String? error;
  // The fields show their problems only after a try to send them.
  var _isChecked = false;

  // False when an alarm opened over the page: a pop would close the alarm.
  bool get _isOnTop => mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  // Runs [action], or shows the problems when there are any.
  void submit(List<String?> problems, VoidCallback action) {
    setState(() => _isChecked = problems.any((problem) => problem != null));
    if (!_isChecked) action();
  }

  List<String?> shown(List<String?> problems) =>
      _isChecked ? problems : List.filled(problems.length, null);

  // Lets a password manager offer to save what was typed.
  void savePassword() => TextInput.finishAutofillContext();

  // For the paths behind the security check: runs [request] with the token of a passed one.
  Future<void> sendChecked(
    Future<void> Function(AuthApi api, String check) request,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final check = await showTurnstileSheet(context);
    if (check == null || !mounted) return;
    await send((api) async {
      await request(api, check);
      savePassword();
    });
  }

  // The page can be closed before the answer comes, so [request] takes what it needs from `ref` and `context` beforehand.
  Future<void> send(Future<void> Function(AuthApi api) request) async {
    final notifier = ref.read(accountProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      isSending = true;
      error = null;
    });
    try {
      await request(ref.read(authApiProvider));
    } on AuthFailure catch (failure) {
      error = failure.message;
      // The server has ended the login, such as after a new password on another phone.
      if (failure == AuthFailure.loggedOut) {
        close();
        if (await saveOrTell(messenger, notifier.clear)) {
          tell(messenger, failure.message);
        }
      }
    } on Exception catch (exception, stack) {
      reportError(exception, stack);
      error = saveFailedMessage;
    } finally {
      if (mounted) setState(() => isSending = false);
    }
  }

  // Every step before the login is done with, so all of its pages close.
  void closeToSettings() {
    if (_isOnTop) Navigator.popUntil(context, (route) => route.isFirst);
  }

  // Back leads to the log in page, also after a sign-up, as the account exists by then.
  void openVerifyEmail(String email, {bool replacesPage = false}) {
    if (!_isOnTop) return;
    const page = AppRoute.verifyEmail;
    if (replacesPage) {
      context.pushReplacementNamed(page.name, extra: email);
    } else {
      context.pushNamed(page.name, extra: email);
    }
  }

  void close() {
    if (_isOnTop) Navigator.pop(context);
  }
}

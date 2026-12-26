import 'package:drift/drift.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/core/sync/sync_api.dart';
import 'package:nudge/core/sync/sync_rows.dart';
import 'package:nudge/core/usage_data/collection.dart';

// Brings the phone and [account] in step. Each step is saved before the next, so a sync that is cut off goes on from there. It stops when [isCurrent] says that the user has logged out by now, or an erased phone would fill up again. Returns how many rows came and went.
Future<({int received, int sent})> syncData(
  AppDatabase database,
  SyncApi api,
  Account account, {
  required bool Function() isCurrent,
}) async {
  var received = 0;
  var sent = 0;
  ({int received, int sent}) counts() => (received: received, sent: sent);
  var SyncOwner(:change, :missingAfter, :missingBefore) = await claimData(
    database,
    account.userId,
  );
  // Reads before it sends, so that it knows every earlier change. The newest days come first.
  var isRead = false;
  while (!isRead) {
    final after = missingAfter ?? change;
    final page = await _patiently(
      () => api.pull(account, after: after, before: missingBefore),
      isCurrent,
    );
    if (!isCurrent()) return counts();
    // The number at the first page counts: what comes in during a long download is read after it.
    if (missingBefore == null) change = page.change;
    missingBefore = page.before;
    missingAfter = missingBefore == null ? null : after;
    isRead = missingBefore == null && change == page.change;
    await savePage(
      database,
      page.rows,
      SyncOwnersCompanion(
        change: Value(change),
        missingAfter: Value(missingAfter),
        missingBefore: Value(missingBefore),
        isDownloaded: isRead ? const Value(true) : const Value.absent(),
      ),
    );
    received += page.rows.length;
  }
  while (true) {
    final rows = await unsentRows(database);
    if (rows.isEmpty || !isCurrent()) return counts();
    final answer = await _patiently(() => api.push(account, rows), isCurrent);
    if (!isCurrent()) return counts();
    // The very next number means that no other phone wrote in between, so these rows do not have to be read back.
    if (answer.change == change + 1) change = answer.change;
    // Refused rows count as sent too, or they would be sent forever. The app has the same limits as the server, so this is a mistake in one of them.
    if (answer.refused > 0) {
      reportError(StateError('Sync refused rows'), StackTrace.current);
    }
    await markSent(database, rows, change: change);
    sent += rows.length;
  }
}

// The server takes only so many requests a minute, and a long history needs more. Waits and asks again, unless the sync has to stop by then.
Future<Answer> _patiently<Answer>(
  Future<Answer> Function() request,
  bool Function() isCurrent,
) async {
  while (true) {
    try {
      return await request();
    } on AuthFailure catch (failure) {
      if (failure != AuthFailure.tooManyTries) rethrow;
      await Future<void>.delayed(syncRetryDelay);
      if (!isCurrent()) rethrow;
    }
  }
}

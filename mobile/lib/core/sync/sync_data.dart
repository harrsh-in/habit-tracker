import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/core/sync/sync_api.dart';
import 'package:nudge/core/sync/sync_rows.dart';
import 'package:nudge/core/usage_data/collection.dart';

// Brings the phone and [account] in step. Each step is saved before the next, so a sync that is cut off goes on from there. It stops when [isCurrent] says that the user has logged out by now, or an erased phone would fill up again.
Future<void> syncData(
  AppDatabase database,
  SyncApi api,
  Account account, {
  required bool Function() isCurrent,
}) async {
  var change = await claimData(database, account.userId);
  // Reads before it sends, so that it knows every earlier change.
  var hasMore = true;
  while (hasMore) {
    final page = await api.pull(account, after: change);
    if (!isCurrent()) return;
    await savePage(database, page);
    (:change, :hasMore, rows: _) = page;
  }
  while (true) {
    final rows = await unsentRows(database);
    if (rows.isEmpty || !isCurrent()) return;
    final sent = await api.push(account, rows);
    if (!isCurrent()) return;
    // The very next number means that no other phone wrote in between, so these rows do not have to be read back.
    if (sent.change == change + 1) change = sent.change;
    // Refused rows count as sent too, or they would be sent forever. The app has the same limits as the server, so this is a mistake in one of them.
    if (sent.refused > 0) {
      reportError(StateError('Sync refused rows'), StackTrace.current);
    }
    await markSent(database, rows, change: change);
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_api.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/sync/sync_rows.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/confirm_dialog.dart';
import 'package:nudge/core/widgets/field_row.dart';

// The last row of Settings (user choice). Nothing when nobody is logged in.
class LogOutRow extends ConsumerStatefulWidget {
  const LogOutRow({super.key});

  @override
  ConsumerState<LogOutRow> createState() => _LogOutRowState();
}

class _LogOutRowState extends ConsumerState<LogOutRow> {
  // The last sync can take a while, and a second tap must not ask twice.
  var _isBusy = false;

  // Sends what is left first, then asks, as a logout erases the data on this phone (user choice).
  Future<void> _ask(Account account) async {
    final database = ref.read(databaseProvider);
    final sync = ref.read(syncProvider.notifier).sync;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isBusy = true);
    await saveOrTell(messenger, () async {
      Future<bool> isAllSent() async => (await unsentRows(database)).isEmpty;
      var isSafe = await isAllSent();
      if (!isSafe) {
        await sync();
        isSafe = await isAllSent();
      }
      if (!mounted) return;
      final isConfirmed = await showConfirmDialog(
        context,
        title: isSafe ? 'Log out?' : 'Log out and lose changes?',
        message: isSafe
            ? 'This deletes all habits, tasks, results and categories from this phone. They stay in your account, and come back when you log in again.'
            : 'Your last changes are not in your account yet, as the sync did not work. If you log out now, they are lost for good.\n\nEverything else is deleted from this phone too, but stays in your account.',
        confirmLabel: 'Log out',
      );
      if (isConfirmed && mounted) await _logOut(database, account);
    });
    if (mounted) setState(() => _isBusy = false);
  }

  Future<void> _logOut(AppDatabase database, Account account) async {
    final api = ref.read(authApiProvider);
    // First the login, or a sync would bring the data back.
    await ref.read(accountProvider.notifier).clear();
    await eraseData(database);
    logEvent(UsageEvent.loggedOut);
    // Works offline too. The server then ends the login on its own after 30 days.
    api.logOut(account).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(accountProvider).value;
    if (account == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: space24),
      child: FieldRow(
        label: 'Log out',
        icon: Icons.logout,
        inset: 0,
        trailing: _isBusy
            ? Text(
                syncingLabel,
                style: rowStyle.copyWith(color: context.colors.muted),
              )
            : const SizedBox.shrink(),
        onTap: _isBusy ? null : () => _ask(account),
      ),
    );
  }
}

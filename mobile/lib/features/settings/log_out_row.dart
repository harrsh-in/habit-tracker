import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/log_out.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/sync/phone_data.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/field_row.dart';
import 'package:nudge/features/settings/confirm_log_out.dart';
import 'package:nudge/features/settings/send_last_changes.dart';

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
      final isAllSent = await sendLastChanges(database, sync);
      if (!mounted) return;
      final isConfirmed = await confirmLogOut(context, isAllSent: isAllSent);
      if (isConfirmed && mounted) await logOut(ref, account, eraseData);
    });
    if (mounted) setState(() => _isBusy = false);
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

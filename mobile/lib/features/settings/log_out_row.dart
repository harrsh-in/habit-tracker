import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/account/auth_api.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/field_row.dart';

// The last row of Settings (user choice). Nothing when nobody is logged in.
class LogOutRow extends ConsumerWidget {
  const LogOutRow({super.key});

  Future<void> _logOut(WidgetRef widgetRef, Account account) async {
    final api = widgetRef.read(authApiProvider);
    await widgetRef.read(accountProvider.notifier).clear();
    logEvent('logged_out');
    // Works offline too. The server then ends the login on its own after 30 days.
    api.logOut(account).ignore();
  }

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final account = widgetRef.watch(accountProvider).value;
    if (account == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: space24),
      child: FieldRow(
        label: 'Log out',
        icon: Icons.logout,
        inset: 0,
        trailing: const SizedBox.shrink(),
        onTap: () => saveOrTell(
          ScaffoldMessenger.of(context),
          () => _logOut(widgetRef, account),
        ),
      ),
    );
  }
}

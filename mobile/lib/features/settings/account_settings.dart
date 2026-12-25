import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/account/auth_failure.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/widgets/field_hint.dart';
import 'package:nudge/features/settings/page_row.dart';
import 'package:nudge/features/settings/sync_row.dart';

class AccountSettings extends ConsumerWidget {
  const AccountSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final saved = widgetRef.watch(accountProvider);
    // An empty row, so a logged-in user never sees "Log in" first.
    if (saved.isLoading) return const SizedBox(height: rowHeight);
    if (saved.value == null) {
      final problem = widgetRef.watch(syncProvider).problem;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageRow(
            label: 'Log in',
            icon: Icons.login,
            route: AppRoute.logIn,
          ),
          // A sync can find out that the server has ended the login. Any other problem is of no use without one.
          FieldHint(problem == AuthFailure.loggedOut.message ? problem : null),
        ],
      );
    }
    return const Column(
      children: [
        PageRow(
          label: 'Account details',
          icon: nameIcon,
          route: AppRoute.account,
        ),
        SyncRow(),
      ],
    );
  }
}

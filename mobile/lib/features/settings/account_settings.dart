import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/features/settings/page_row.dart';

class AccountSettings extends ConsumerWidget {
  const AccountSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final saved = widgetRef.watch(accountProvider);
    // An empty row, so a logged-in user never sees "Log in" first.
    if (saved.isLoading) return const SizedBox(height: rowHeight);
    return saved.value == null
        ? const PageRow(
            label: 'Log in',
            icon: Icons.login,
            route: AppRoute.logIn,
          )
        : const PageRow(
            label: 'Account details',
            icon: nameIcon,
            route: AppRoute.account,
          );
  }
}

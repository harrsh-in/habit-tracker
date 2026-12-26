import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/is_on_top.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/delete_row.dart';
import 'package:nudge/core/widgets/field_row.dart';
import 'package:nudge/core/widgets/hairline.dart';
import 'package:nudge/features/account/account_page.dart';
import 'package:nudge/features/account/change_name_dialog.dart';
import 'package:nudge/features/account/change_password_form.dart';
import 'package:nudge/features/account/delete_account_dialog.dart';

// The details of the logged-in user, each changed on its own (user choice).
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final account = widgetRef.watch(accountProvider).value;
    // Nothing is left to show after a deletion, an ended login or a block. `isOnTop` also builds this page again once a dialog over it has closed.
    if (account == null) {
      if (isOnTop(context)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted && isOnTop(context)) Navigator.pop(context);
        });
      }
      return const SizedBox.shrink();
    }
    return AccountPage(
      title: 'Account details',
      children: [
        FieldRow(
          label: 'Name',
          icon: nameIcon,
          inset: 0,
          value: account.name,
          onTap: () => showChangeNameDialog(context, account),
        ),
        FieldRow(
          label: 'Email',
          icon: emailIcon,
          inset: 0,
          value: account.email,
          onTap: () =>
              context.pushNamed(AppRoute.changeEmail.name, extra: account),
        ),
        const SizedBox(height: space24),
        ChangePasswordForm(account),
        const SizedBox(height: space12),
        const Hairline(),
        DeleteRow(
          label: 'Delete account',
          inset: 0,
          onTap: () => showDeleteAccountDialog(context, account),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/widgets/confirm_dialog.dart';

// Asks before a logout erases the phone, and says so when changes would be lost. Returns true to log out.
Future<bool> confirmLogOut(BuildContext context, {required bool isAllSent}) =>
    showConfirmDialog(
      context,
      title: isAllSent ? 'Log out?' : 'Log out and lose changes?',
      message: isAllSent
          ? 'This deletes all habits, tasks, results and categories from this phone. They stay in your account, and you need Nudge Pro to get them back.'
          : 'Your last changes are not in your account yet. If you log out now, they are lost for good.\n\nEverything else is deleted from this phone too. It stays in your account, and you need Nudge Pro to get it back.',
      confirmLabel: 'Log out',
    );

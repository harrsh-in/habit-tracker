import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/confirm_dialog.dart';

// Sets or clears the tombstone, so sync can carry both the delete and the undo.
Future<void> _setDeleted(
  AppDatabase database,
  String actionId, {
  required bool isDeleted,
}) {
  final now = timestamp();
  return (database.update(
    database.actions,
  )..where((action) => action.actionId.equals(actionId))).write(
    ActionsCompanion(
      deletedAt: Value(isDeleted ? now : null),
      updatedAt: Value(now),
    ),
  );
}

// Asks first, then deletes the item and offers an undo in a snackbar. Returns true when the item was deleted.
Future<bool> confirmDeleteAction(
  BuildContext context,
  AppDatabase database,
  ActionItem item,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final muted = context.colors.muted;
  final kind = item.kind.label;
  final isConfirmed = await showConfirmDialog(
    context,
    title: 'Delete ${kind.toLowerCase()}?',
    message: '"${item.title}" will be deleted.',
    confirmLabel: 'Delete',
  );
  if (!isConfirmed) return false;
  Future<bool> setDeleted({required bool isDeleted}) =>
      saveOrTell(messenger, () async {
        await _setDeleted(database, item.actionId, isDeleted: isDeleted);
        logEvent(isDeleted ? UsageEvent.itemDeleted : UsageEvent.itemRestored, {
          'kind': item.kind.name,
        });
      });
  if (!await setDeleted(isDeleted: true)) return false;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        // Flutter keeps a snackbar with an action open until it is closed by hand.
        persist: false,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: space2,
          children: [
            Text('$kind deleted', style: rowStyle),
            Text(
              '"${item.title}" was removed from your list.',
              style: hintStyle.copyWith(color: muted),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            haptic();
            setDeleted(isDeleted: false);
          },
        ),
      ),
    );
  return true;
}

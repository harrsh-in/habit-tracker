import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';

// Sets or clears the tombstone, so sync can carry both the delete and the undo.
Future<void> _setDeleted(
  AppDatabase database,
  String actionId, {
  required bool deleted,
}) {
  final now = DateTime.now().millisecondsSinceEpoch;
  return (database.update(
    database.actions,
  )..where((action) => action.actionId.equals(actionId))).write(
    ActionsCompanion(
      deletedAt: Value(deleted ? now : null),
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
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => DialogFrame(
      title: 'Delete ${kind.toLowerCase()}?',
      confirmLabel: 'Delete',
      confirmColor: dialogContext.colors.failed,
      onConfirm: () => Navigator.pop(dialogContext, true),
      child: Padding(
        padding: const EdgeInsets.all(sidePadding),
        child: Text('"${item.title}" will be deleted.', style: rowStyle),
      ),
    ),
  );
  if (confirmed != true) return false;
  Future<bool> setDeleted({required bool deleted}) =>
      saveOrTell(messenger, () async {
        await _setDeleted(database, item.actionId, deleted: deleted);
        logEvent(deleted ? 'item_deleted' : 'item_restored', {
          'kind': item.kind.name,
        });
      });
  if (!await setDeleted(deleted: true)) return false;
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
            setDeleted(deleted: false);
          },
        ),
      ),
    );
  return true;
}

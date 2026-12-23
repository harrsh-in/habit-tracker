import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/number_format.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/widgets/amount_dialog.dart';

// Asks for the number of a numeric item on [day] and saves it, the only way to change it (user choice). An empty field clears the number. [onEdited] is called just before the save.
Future<void> editAmount(
  BuildContext context,
  WidgetRef widgetRef, {
  required ActionItem item,
  required DateTime day,
  required Entry? entry,
  required double target,
  VoidCallback? onEdited,
}) async {
  final edited = await showAmountDialog(
    context,
    hint: 'Target: ${item.amountLabel(target)}',
    initial: entry?.amount,
  );
  if (edited == null || !context.mounted) return;
  final database = widgetRef.read(databaseProvider);
  final messenger = ScaffoldMessenger.of(context);
  onEdited?.call();
  await saveOrTell(
    messenger,
    () => saveAmount(
      database,
      item.actionId,
      day,
      amount: edited.amount,
      target: target,
    ),
  );
}

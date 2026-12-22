import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:material_ui/material_ui.dart';

// Asks before the form is closed with edits. Returns true to discard them.
Future<bool> confirmDiscard(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => DialogFrame(
        title: 'Discard changes?',
        cancelLabel: 'Keep editing',
        confirmLabel: 'Discard',
        confirmColor: dialogContext.colors.failed,
        onConfirm: () => Navigator.pop(dialogContext, true),
        child: const Padding(
          padding: EdgeInsets.all(sidePadding),
          child: Text('Your changes will be lost.', style: rowStyle),
        ),
      ),
    ) ??
    false;

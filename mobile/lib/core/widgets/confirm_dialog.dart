import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';

// Asks before something is lost, with the confirm button in red. Returns true only for that button.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = defaultCancelLabel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => DialogFrame(
        title: title,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        confirmColor: dialogContext.colors.failed,
        onConfirm: () => Navigator.pop(dialogContext, true),
        child: Padding(
          padding: const EdgeInsets.all(sidePadding),
          child: Text(message, style: rowStyle),
        ),
      ),
    ) ??
    false;

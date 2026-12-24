import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/widgets/confirm_dialog.dart';

// Asks before the form is closed with edits. Returns true to discard them.
Future<bool> confirmDiscard(BuildContext context) => showConfirmDialog(
  context,
  title: 'Discard changes?',
  message: 'Your changes will be lost.',
  confirmLabel: 'Discard',
  cancelLabel: 'Keep editing',
);

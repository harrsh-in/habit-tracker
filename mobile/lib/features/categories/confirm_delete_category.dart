import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/widgets/confirm_dialog.dart';

// Asks before a category is deleted, and says where its items go.
Future<bool> confirmDeleteCategory(BuildContext context, String name) =>
    showConfirmDialog(
      context,
      title: 'Delete category?',
      message: '"$name" will be deleted. Its habits and tasks move to "Other".',
      confirmLabel: 'Delete',
    );

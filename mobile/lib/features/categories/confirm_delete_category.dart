import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:material_ui/material_ui.dart';

// Asks before a category is deleted, and says where its items go.
Future<bool> confirmDeleteCategory(BuildContext context, String name) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => DialogFrame(
        title: 'Delete category?',
        confirmLabel: 'Delete',
        confirmColor: dialogContext.colors.failed,
        onConfirm: () => Navigator.pop(dialogContext, true),
        child: Padding(
          padding: const EdgeInsets.all(sidePadding),
          child: Text(
            '"$name" will be deleted. Its habits and tasks move to "Other".',
            style: rowStyle,
          ),
        ),
      ),
    ) ??
    false;

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';

enum PhoneData { add, delete }

// Asks what a login does with the data that is on the phone already (user choice). Null when the user closes the question.
Future<PhoneData?> askPhoneData(
  BuildContext context,
  String email,
) => showDialog<PhoneData>(
  context: context,
  builder: (dialogContext) => DialogFrame(
    title: 'This phone already has data',
    footer: Padding(
      padding: const EdgeInsets.all(sidePadding),
      child: Column(
        spacing: space4,
        children: [
          FilledButton(
            onPressed: withHaptic(
              () => Navigator.pop(dialogContext, PhoneData.add),
            ),
            child: const Text('Add to account'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: dialogContext.colors.failed,
              minimumSize: const Size.fromHeight(tapTargetSize),
            ),
            onPressed: withHaptic(
              () => Navigator.pop(dialogContext, PhoneData.delete),
            ),
            child: const Text('Delete from phone'),
          ),
        ],
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(sidePadding),
      child: Text(
        'What should happen to the habits, tasks and categories on this phone?\n\nAdd them to $email, together with what is there already, or delete them from this phone for good.',
        style: rowStyle,
      ),
    ),
  ),
);

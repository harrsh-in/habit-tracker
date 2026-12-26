import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/dialog_buttons.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/core/widgets/main_button.dart';
import 'package:nudge/core/widgets/quiet_button.dart';

enum PhoneData { add, delete }

// Asks what a login does with the data that is on the phone already (user choice). Null when the user closes the question.
Future<PhoneData?> askPhoneData(
  BuildContext context,
  String email,
) => showDialog<PhoneData>(
  context: context,
  builder: (dialogContext) => DialogFrame(
    title: 'This phone already has data',
    footer: DialogButtons([
      MainButton(
        'Add to account',
        onPressed: () => Navigator.pop(dialogContext, PhoneData.add),
      ),
      QuietButton(
        'Delete from phone',
        color: dialogContext.colors.failed,
        onPressed: () => Navigator.pop(dialogContext, PhoneData.delete),
      ),
    ]),
    padding: const EdgeInsets.all(sidePadding),
    child: Text(
      'What should happen to the habits, tasks and categories on this phone?\n\nAdd them to $email, together with what is there already, or delete them from this phone for good.',
      style: rowStyle,
    ),
  ),
);

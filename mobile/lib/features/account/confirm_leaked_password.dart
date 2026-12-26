import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/dialog_buttons.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';
import 'package:nudge/core/widgets/main_button.dart';
import 'package:nudge/core/widgets/quiet_button.dart';

// Only a warning: the user may keep the password. "Choose another" is the highlighted button (user choice). Returns true for "Use it anyway".
Future<bool> confirmLeakedPassword(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => DialogFrame(
        title: 'This password has leaked',
        footer: DialogButtons([
          MainButton(
            'Choose another',
            onPressed: () => Navigator.pop(dialogContext, false),
          ),
          QuietButton(
            'Use it anyway',
            color: dialogContext.colors.muted,
            onPressed: () => Navigator.pop(dialogContext, true),
          ),
        ]),
        padding: const EdgeInsets.all(sidePadding),
        child: const Text(
          'It was found in a data leak, not from this app. Others can guess it more easily, so it is better to choose another one.',
          style: rowStyle,
        ),
      ),
    ) ??
    false;

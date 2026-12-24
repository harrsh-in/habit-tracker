import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/dialog_frame.dart';

// Only a warning: the user may keep the password. "Choose another" is the highlighted button (user choice). Returns true for "Use it anyway".
Future<bool> confirmLeakedPassword(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => DialogFrame(
        title: 'This password has leaked',
        footer: Padding(
          padding: const EdgeInsets.all(sidePadding),
          child: Column(
            spacing: space4,
            children: [
              FilledButton(
                onPressed: withHaptic(
                  () => Navigator.pop(dialogContext, false),
                ),
                child: const Text('Choose another'),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: dialogContext.colors.muted,
                  minimumSize: const Size.fromHeight(tapTargetSize),
                ),
                onPressed: withHaptic(() => Navigator.pop(dialogContext, true)),
                child: const Text('Use it anyway'),
              ),
            ],
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.all(sidePadding),
          child: Text(
            'It was found in a data leak, not from this app. Others can guess it more easily, so it is better to choose another one.',
            style: rowStyle,
          ),
        ),
      ),
    ) ??
    false;

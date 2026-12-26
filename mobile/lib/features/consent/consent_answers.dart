import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/widgets/dialog_buttons.dart';
import 'package:nudge/core/widgets/main_button.dart';

// "Allow" is filled (user choice). "No thanks" stays an outlined button of the same size with full text color, never bare or faded text: the French regulator calls a weaker way to refuse a dark pattern (https://www.cnil.fr/en/dark-patterns-cookie-banners-cnil-issues-formal-notice-website-publishers).
class ConsentAnswers extends StatelessWidget {
  const ConsentAnswers({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DialogButtons([
      MainButton('Allow', onPressed: () => Navigator.pop(context, true)),
      MainButton(
        'No thanks',
        style: FilledButton.styleFrom(
          backgroundColor: colors.surface,
          foregroundColor: colors.text,
          side: BorderSide(color: colors.border),
        ),
        onPressed: () => Navigator.pop(context, false),
      ),
    ]);
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';

// "Allow" is filled (user choice). "No thanks" stays an outlined button of the same size with full text color, never bare or faded text: the French regulator calls a weaker way to refuse a dark pattern (https://www.cnil.fr/en/dark-patterns-cookie-banners-cnil-issues-formal-notice-website-publishers).
class ConsentAnswers extends StatelessWidget {
  const ConsentAnswers({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.all(sidePadding),
      child: Column(
        spacing: space4,
        children: [
          FilledButton(
            onPressed: withHaptic(() => Navigator.pop(context, true)),
            child: const Text('Allow'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.elevated,
              foregroundColor: colors.text,
              side: BorderSide(color: colors.border),
            ),
            onPressed: withHaptic(() => Navigator.pop(context, false)),
            child: const Text('No thanks'),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';

// The way between log in and sign up, at the bottom of both pages.
class PageSwitch extends StatelessWidget {
  const PageSwitch({
    required this.question,
    required this.label,
    required this.onTap,
    super.key,
  });

  final String question;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      minimumSize: const Size.fromHeight(tapTargetSize),
      textStyle: rowStyle,
    ),
    onPressed: withHaptic(onTap),
    child: Text.rich(
      TextSpan(
        text: '$question ',
        style: TextStyle(color: context.colors.muted),
        children: [
          TextSpan(
            text: label,
            style: TextStyle(color: context.colors.highlight),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    ),
  );
}

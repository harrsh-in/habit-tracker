import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/text_styles.dart';

// A quiet line that explains something.
class HintText extends StatelessWidget {
  const HintText(this.text, {this.textAlign, super.key});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: hintStyle.copyWith(color: context.colors.muted),
  );
}

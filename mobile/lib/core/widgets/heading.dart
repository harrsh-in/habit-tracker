import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/text_styles.dart';

// A title that screen readers list as a heading.
class Heading extends StatelessWidget {
  const Heading(
    this.text, {
    this.style = titleStyle,
    this.textAlign,
    super.key,
  });

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: style, textAlign: textAlign),
  );
}

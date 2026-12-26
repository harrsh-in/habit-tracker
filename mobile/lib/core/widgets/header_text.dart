import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/tappable.dart';

// The title or the subtitle of an arrow header, a button of its own. A null [onTap] leaves it plain text.
class HeaderText extends StatelessWidget {
  const HeaderText(
    this.text, {
    required this.style,
    required this.onTap,
    required this.padding,
    super.key,
  });

  final String text;
  final TextStyle style;
  final VoidCallback? onTap;
  // Above and below the text, which sets the height of the tap area.
  final double padding;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: space16, vertical: padding),
      child: FadeOnChange(
        value: text,
        child: Text(text, style: style),
      ),
    ),
  );
}

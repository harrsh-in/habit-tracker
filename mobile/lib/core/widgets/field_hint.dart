import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/reveal.dart';

// One quiet line of text that grows in under a row or button. Nothing is shown when [message] is null.
class FieldHint extends StatelessWidget {
  const FieldHint(
    this.message, {
    this.indent = rowTextInset,
    this.color,
    super.key,
  });

  final String? message;
  final double indent;
  // Defaults to the text color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = message;
    return Reveal(
      child: text == null
          ? null
          : Semantics(
              liveRegion: true,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  indent,
                  space6,
                  sidePadding,
                  space12,
                ),
                child: Text(
                  text,
                  style: hintStyle.copyWith(
                    color: color ?? context.colors.text,
                  ),
                ),
              ),
            ),
    );
  }
}

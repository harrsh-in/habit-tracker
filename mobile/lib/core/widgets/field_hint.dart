import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// One quiet line of text that grows in under a row or button. Nothing is shown when [message] is null.
class FieldHint extends StatelessWidget {
  const FieldHint(this.message, {this.indent = rowTextInset, super.key});

  final String? message;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final text = message;
    return AnimatedSize(
      duration: fadeDuration,
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: double.infinity,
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
                    style: hintStyle.copyWith(color: context.colors.text),
                  ),
                ),
              ),
      ),
    );
  }
}

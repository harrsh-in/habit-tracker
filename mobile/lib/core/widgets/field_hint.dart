import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:material_ui/material_ui.dart';

// One quiet line of amber text that grows in under a row or button. Nothing
// is shown when [message] is null.
class FieldHint extends StatelessWidget {
  const FieldHint(this.message, {this.indent = 60, super.key});

  final String? message;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final text = message;
    return AnimatedSize(
      duration: const Duration(milliseconds: 150),
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: double.infinity,
        child: text == null
            ? null
            : Semantics(
                liveRegion: true,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(indent, 6, 24, 12),
                  child: Text(
                    text,
                    style: rowStyle.copyWith(
                      fontSize: 13,
                      color: context.colors.attention,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

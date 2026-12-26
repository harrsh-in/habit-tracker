import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';

// One rule of a password, checked off once it is met, and red when the form says it is missing.
class PasswordCheck extends StatelessWidget {
  const PasswordCheck(
    this.label, {
    required this.isMet,
    required this.hasProblem,
    super.key,
  });

  final String label;
  final bool isMet;
  final bool hasProblem;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isMet
        ? colors.done
        : hasProblem
        ? colors.failed
        : colors.muted;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: space8,
        children: [
          FadeOnChange(
            value: isMet,
            child: Icon(
              isMet ? Icons.check : Icons.close,
              size: smallIconSize,
              color: color,
              semanticLabel: isMet ? 'Done' : 'To do',
            ),
          ),
          Expanded(
            child: Text(label, style: hintStyle.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}

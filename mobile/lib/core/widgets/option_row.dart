import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/dot.dart';
import 'package:nudge/core/widgets/tappable.dart';

class OptionRow extends StatelessWidget {
  const OptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.highlight : colors.border;
    return Semantics(
      button: true,
      selected: selected,
      child: Tappable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: sidePadding,
            vertical: space14,
          ),
          child: Row(
            spacing: rowGap,
            children: [
              AnimatedContainer(
                duration: fadeDuration,
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 1.2),
                ),
                child: AnimatedSwitcher(
                  duration: fadeDuration,
                  child: selected ? Dot(color) : null,
                ),
              ),
              Expanded(
                // A trailing that does not fit beside the label goes under it, so large text is never cut.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: rowGap,
                  children: [
                    Text(label, style: rowStyle),
                    ?trailing,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

class OptionRow extends StatelessWidget {
  const OptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.multi = false,
    this.trailing,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool multi;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.highlight : colors.border;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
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
                  shape: multi ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: multi
                      ? BorderRadius.circular(tinyRadius)
                      : null,
                  border: Border.all(color: color, width: 1.2),
                ),
                child: AnimatedSwitcher(
                  duration: fadeDuration,
                  child: selected
                      ? multi
                            ? Icon(
                                Icons.check,
                                size: tinyIconSize,
                                color: color,
                              )
                            : DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color,
                                ),
                                child: const SizedBox.square(
                                  dimension: dotSize,
                                ),
                              )
                      : null,
                ),
              ),
              Expanded(child: Text(label, style: rowStyle)),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

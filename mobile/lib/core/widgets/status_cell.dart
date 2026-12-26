import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/status_style.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/icon_disc.dart';
import 'package:nudge/core/widgets/tappable.dart';

// One choice of the entry sheet: a disc over a label. Chosen, it takes the color of its status. A null [onTap] means it cannot be chosen.
class StatusCell extends StatelessWidget {
  const StatusCell({
    required this.status,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final ItemStatus status;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = statusStyle(colors, status);
    final quiet = onTap == null ? colors.faint : colors.muted;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: label,
      child: ExcludeSemantics(
        child: Tappable(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: space16),
            child: TweenAnimationBuilder(
              tween: ColorTween(end: selected ? style.color : quiet),
              duration: fadeDuration,
              builder: (_, tint, _) => Column(
                spacing: space8,
                children: [
                  IconDisc(
                    icon: style.icon,
                    color: tint ?? quiet,
                    fill: selected ? style.fill : colors.subtle,
                    duration: fadeDuration,
                  ),
                  AnimatedContainer(
                    duration: fadeDuration,
                    padding: const EdgeInsets.symmetric(
                      horizontal: space10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: corners,
                      color: selected ? style.fill : null,
                    ),
                    child: Text(label, style: labelStyle.copyWith(color: tint)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

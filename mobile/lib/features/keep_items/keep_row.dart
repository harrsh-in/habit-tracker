import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/icon_disc.dart';
import 'package:nudge/core/widgets/item_icon.dart';
import 'package:nudge/core/widgets/tappable.dart';

// One item of the choice. The disc shows what happens to it once Pro ends: it stays open, or it locks.
class KeepRow extends StatelessWidget {
  const KeepRow(
    this.item, {
    required this.isKept,
    required this.onTap,
    super.key,
  });

  final ActionItem item;
  final bool isKept;
  // Null while no more can be chosen.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isKept,
        enabled: onTap != null,
        child: Tappable(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: sidePadding,
              vertical: space12,
            ),
            child: Row(
              spacing: rowGap,
              children: [
                ItemIcon(item.categoryId),
                Expanded(child: Text(item.title, style: rowStyle)),
                IconDisc(
                  icon: isKept ? Icons.check : lockIcon,
                  color: isKept ? colors.onHighlight : colors.muted,
                  fill: isKept ? colors.highlight : colors.subtle,
                  duration: fadeDuration,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

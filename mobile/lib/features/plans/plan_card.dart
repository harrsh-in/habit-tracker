import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/categories.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/hairline.dart';
import 'package:nudge/core/widgets/item_header.dart';
import 'package:nudge/core/widgets/meta_chip.dart';

// The card every tab of Plans uses: the title of [item] over [chip] and its category, an optional [body], then the [figures] and the [actions] under a hairline.
class PlanCard extends ConsumerWidget {
  const PlanCard({
    required this.item,
    required this.chip,
    required this.figures,
    required this.actions,
    this.body,
    super.key,
  });

  final ActionItem item;
  final String chip;
  final Widget? body;
  final List<Widget> figures;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final colors = context.colors;
    final color = switch (widgetRef.watch(categoryProvider(item.categoryId))) {
      final category? => Color(category.color),
      null => null,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(largeRadius),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              space16,
              space16,
              space16,
              space12,
            ),
            child: ItemHeader(
              item: item,
              // The chip takes the category color (user choice, from the screenshot).
              chip: MetaChip(
                chip,
                color: color == null ? null : colors.readable(color),
                fill: color == null ? null : colors.readableSoft(color),
              ),
            ),
          ),
          if (body case final content?)
            Padding(
              padding: const EdgeInsets.fromLTRB(space12, 0, space12, space12),
              child: content,
            ),
          const Hairline(),
          Padding(
            padding: const EdgeInsets.fromLTRB(space16, space4, space4, space4),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(spacing: space12, children: figures),
                ),
                ...actions,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

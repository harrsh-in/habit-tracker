import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/item_icon.dart';
import 'package:nudge/core/widgets/meta_chip.dart';

// The title of an item over a [chip] on the left, the category tile on the right.
class ItemHeader extends StatelessWidget {
  const ItemHeader({required this.item, required this.chip, super.key});

  final ActionItem item;
  final MetaChip chip;

  @override
  Widget build(BuildContext context) => Row(
    spacing: rowGap,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: space8,
          children: [
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: headingStyle,
            ),
            chip,
          ],
        ),
      ),
      ItemIcon(item.categoryId),
    ],
  );
}

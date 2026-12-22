import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/features/today/item_icon.dart';
import 'package:habit_tracker/features/today/meta_chip.dart';
import 'package:material_ui/material_ui.dart';

// Title and date of the entry on the left, the category tile on the right.
class EntrySheetHeader extends StatelessWidget {
  const EntrySheetHeader({required this.item, required this.day, super.key});

  final ActionItem item;
  final DateTime day;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(sidePadding, 20, sidePadding, space16),
    child: Row(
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
              MetaChip(
                MaterialLocalizations.of(context).formatCompactDate(day),
              ),
            ],
          ),
        ),
        ItemIcon(item.category),
      ],
    ),
  );
}

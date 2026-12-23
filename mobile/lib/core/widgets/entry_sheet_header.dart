import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/item_header.dart';
import 'package:habit_tracker/core/widgets/meta_chip.dart';
import 'package:material_ui/material_ui.dart';

// The item a sheet is about, with the [day] it changes.
class EntrySheetHeader extends StatelessWidget {
  const EntrySheetHeader({required this.item, required this.day, super.key});

  final ActionItem item;
  final DateTime day;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      sidePadding,
      space20,
      sidePadding,
      space16,
    ),
    child: ItemHeader(
      item: item,
      chip: MetaChip(MaterialLocalizations.of(context).formatCompactDate(day)),
    ),
  );
}

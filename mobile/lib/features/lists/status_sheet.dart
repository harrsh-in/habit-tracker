import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/widgets/entry_sheet_header.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/core/widgets/status_cells.dart';
import 'package:material_ui/material_ui.dart';

// Asks for the status of [item] on [day], today or earlier. Returns null when the sheet is closed with no choice.
Future<ItemStatus?> showStatusSheet(
  BuildContext context, {
  required ActionItem item,
  required DateTime day,
  required ItemStatus selected,
}) => showModalBottomSheet<ItemStatus>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (sheetContext) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        EntrySheetHeader(item: item, day: day),
        const Hairline(),
        StatusCells(
          statuses: const [
            ItemStatus.pending,
            ItemStatus.skipped,
            ItemStatus.done,
            ItemStatus.failed,
          ],
          selected: selected,
          future: false,
          onSelect: (status) => Navigator.pop(sheetContext, status),
        ),
      ],
    ),
  ),
);

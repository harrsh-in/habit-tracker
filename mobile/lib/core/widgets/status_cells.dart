import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/status_style.dart';
import 'package:nudge/core/widgets/divided_row.dart';
import 'package:nudge/core/widgets/status_cell.dart';

// The statuses of a day to choose from, side by side, the same in every sheet. A one-off task is only Pending or Done (user choice). A day ahead cannot be done or failed yet.
class StatusCells extends StatelessWidget {
  const StatusCells({
    required this.isOneOff,
    required this.selected,
    required this.future,
    required this.onSelect,
    super.key,
  });

  final bool isOneOff;
  final ItemStatus selected;
  final bool future;
  final ValueChanged<ItemStatus> onSelect;

  @override
  Widget build(BuildContext context) => DividedRow([
    for (final status in [
      ItemStatus.pending,
      if (!isOneOff) ItemStatus.skipped,
      ItemStatus.done,
      if (!isOneOff) ItemStatus.failed,
    ])
      StatusCell(
        status: status,
        label: statusAction(status),
        selected: status == selected,
        onTap:
            future && (status == ItemStatus.done || status == ItemStatus.failed)
            ? null
            : () => onSelect(status),
      ),
  ]);
}

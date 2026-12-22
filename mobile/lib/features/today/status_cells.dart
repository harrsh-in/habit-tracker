import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/features/today/status_cell.dart';
import 'package:material_ui/material_ui.dart';

const _cells = [ItemStatus.pending, ItemStatus.done, ItemStatus.failed];

// Pending, Done and Fail side by side. On a future day only Pending can be chosen: nothing can be done or failed yet.
class StatusCells extends StatelessWidget {
  const StatusCells({
    required this.selected,
    required this.future,
    required this.onSelect,
    super.key,
  });

  final ItemStatus selected;
  final bool future;
  final ValueChanged<ItemStatus> onSelect;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      children: [
        for (final (index, status) in _cells.indexed) ...[
          if (index > 0) const Hairline(vertical: true),
          Expanded(
            child: StatusCell(
              status: status,
              label: statusNames[status] ?? status.label,
              selected: status == selected,
              onTap: future && status != ItemStatus.pending
                  ? null
                  : () => onSelect(status),
            ),
          ),
        ],
      ],
    ),
  );
}

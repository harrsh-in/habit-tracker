import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/status_style.dart';
import 'package:nudge/core/widgets/hairline.dart';
import 'package:nudge/core/widgets/status_cell.dart';

// The [statuses] to choose from, side by side. On a future day only Pending can be chosen: nothing can be done or failed yet.
class StatusCells extends StatelessWidget {
  const StatusCells({
    required this.statuses,
    required this.selected,
    required this.future,
    required this.onSelect,
    super.key,
  });

  final List<ItemStatus> statuses;
  final ItemStatus selected;
  final bool future;
  final ValueChanged<ItemStatus> onSelect;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      children: [
        for (final (index, status) in statuses.indexed) ...[
          if (index > 0) const Hairline(vertical: true),
          Expanded(
            child: StatusCell(
              status: status,
              label: statusActions[status] ?? status.label,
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

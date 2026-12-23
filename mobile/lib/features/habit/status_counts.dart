import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// One line per status: its color, name and number of days. It is the legend of the ring and of the year grid.
class StatusCounts extends StatelessWidget {
  const StatusCounts(this.totals, {super.key});

  final Map<ItemStatus, int> totals;

  @override
  Widget build(BuildContext context) => Column(
    spacing: space12,
    children: [
      for (final MapEntry(key: status, value: total) in totals.entries)
        Row(
          spacing: space8,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusStyle(context.colors, status).color,
              ),
              child: const SizedBox.square(dimension: dotSize),
            ),
            Expanded(
              child: Text(
                statusNames[status] ?? status.label,
                style: labelStyle,
              ),
            ),
            Text('$total', style: labelStyle),
          ],
        ),
    ],
  );
}

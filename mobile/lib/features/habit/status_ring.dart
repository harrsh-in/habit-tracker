import 'package:fl_chart/fl_chart.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

const _size = 152.0;
const _thickness = 12.0;
const _hole = _size - 2 * _thickness;

// A thin ring split by status color, with [label] in the middle. A plain grey ring when there are no days.
class StatusRing extends StatelessWidget {
  const StatusRing(
    this.totals, {
    required this.label,
    this.labelColor,
    super.key,
  });

  final Map<ItemStatus, int> totals;
  final String label;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    PieChartSectionData section(int value, Color color) => PieChartSectionData(
      value: value.toDouble(),
      color: color,
      radius: _thickness,
      showTitle: false,
    );
    final sections = [
      for (final MapEntry(key: status, value: total) in totals.entries)
        if (total > 0) section(total, statusStyle(colors, status).color),
    ];
    return SizedBox.square(
      dimension: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            duration: slideDuration,
            curve: motionCurve,
            PieChartData(
              startDegreeOffset: -90,
              sectionsSpace: sections.length > 1 ? space2 : 0,
              centerSpaceRadius: _hole / 2,
              sections: sections.isEmpty
                  ? [section(1, colors.hairline)]
                  : sections,
            ),
          ),
          // Scales down instead of touching the ring at large font sizes.
          SizedBox(
            width: _hole - space24,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: displayStyle.copyWith(color: labelColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

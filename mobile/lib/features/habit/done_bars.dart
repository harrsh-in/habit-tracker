import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_counts.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// One bar of done days for each of [bars], with its count above it (none for an
// empty bar) and its label under the axis.
class DoneBars extends StatelessWidget {
  const DoneBars(this.bars, {super.key});

  final List<Bar> bars;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final top = bars.fold(1, (m, b) => max(m, b.count));
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          // Room above the tallest bar for its count.
          maxY: top * 1.25,
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(
            border: Border(bottom: BorderSide(color: c.hairline)),
          ),
          barTouchData: BarTouchData(
            enabled: false,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => Colors.transparent,
              tooltipPadding: EdgeInsets.zero,
              getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                  BarTooltipItem(
                    '${rod.toY.toInt()}',
                    captionStyle.copyWith(color: c.text),
                  ),
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(
                    bars[value.toInt()].label,
                    style: captionStyle.copyWith(color: c.muted),
                  ),
                ),
              ),
            ),
          ),
          barGroups: [
            for (final (i, bar) in bars.indexed)
              BarChartGroupData(
                x: i,
                showingTooltipIndicators: bar.count > 0 ? [0] : [],
                barRods: [
                  BarChartRodData(
                    toY: bar.count.toDouble(),
                    color: c.done,
                    width: 14,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

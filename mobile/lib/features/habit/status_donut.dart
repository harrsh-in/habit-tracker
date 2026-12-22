import 'package:fl_chart/fl_chart.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_counts.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:material_ui/material_ui.dart';

// Days of each status as a donut with its count on each slice, and a legend.
class StatusDonut extends StatelessWidget {
  const StatusDonut(this.log, {super.key});

  final HabitLog log;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final totals = statusTotals(log);
    return SectionPanel(
      icon: Icons.pie_chart_outline,
      title: 'Success / Fail',
      child: Column(
        spacing: space16,
        children: [
          SizedBox.square(
            dimension: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 48,
                sections: [
                  for (final MapEntry(key: status, value: total)
                      in totals.entries)
                    if (total > 0)
                      PieChartSectionData(
                        value: total.toDouble(),
                        color: statusStyle(colors, status).color,
                        radius: 48,
                        title: '$total',
                        titleStyle: rowStyle.copyWith(
                          color: colors.onHighlight,
                        ),
                      ),
                ],
              ),
            ),
          ),
          Wrap(
            spacing: space16,
            runSpacing: space8,
            children: [
              for (final MapEntry(key: status, value: name)
                  in statusNames.entries)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: space8,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusStyle(colors, status).color,
                      ),
                      child: const SizedBox.square(dimension: dotSize),
                    ),
                    Text(name, style: labelStyle),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

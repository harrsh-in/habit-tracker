import 'package:fl_chart/fl_chart.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_counts.dart';
import 'package:habit_tracker/core/habit_log.dart';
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
    final c = context.colors;
    final totals = statusTotals(log);
    return SectionPanel(
      icon: Icons.pie_chart_outline,
      title: 'Success / Fail',
      child: Column(
        spacing: 16,
        children: [
          SizedBox.square(
            dimension: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 48,
                sections: [
                  for (final e in totals.entries)
                    if (e.value > 0)
                      PieChartSectionData(
                        value: e.value.toDouble(),
                        color: statusStyle(c, e.key).color,
                        radius: 48,
                        title: '${e.value}',
                        titleStyle: rowStyle.copyWith(color: c.onHighlight),
                      ),
                ],
              ),
            ),
          ),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final e in statusNames.entries)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusStyle(c, e.key).color,
                      ),
                      child: const SizedBox.square(dimension: 10),
                    ),
                    Text(e.value, style: labelStyle),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

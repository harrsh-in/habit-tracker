import 'package:habit_tracker/core/habit_counts.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:habit_tracker/features/habit/value_bars.dart';
import 'package:material_ui/material_ui.dart';

// Times completed as bars: the weeks of the month, or the months of the year.
class BarChartCard extends StatelessWidget {
  const BarChartCard(this.span, {super.key});

  final LogSpan span;

  @override
  Widget build(BuildContext context) => SectionPanel(
    icon: Icons.bar_chart,
    title: 'Times completed',
    child: ValueBars(doneBars(span)),
  );
}

import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/number_format.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/features/habit/amount_month.dart';
import 'package:habit_tracker/features/habit/figure_row.dart';
import 'package:habit_tracker/features/habit/habit_counts.dart';
import 'package:habit_tracker/features/habit/section_panel.dart';
import 'package:habit_tracker/features/habit/value_bars.dart';
import 'package:material_ui/material_ui.dart';

// The numbers of a numeric item in the month or year: the total, the average per scheduled day next to the one of the month or year before, and a bar per day or per month.
class AmountCard extends StatelessWidget {
  const AmountCard(this.span, {super.key});

  final LogSpan span;

  @override
  Widget build(BuildContext context) {
    final LogSpan(:log, :first, :previous) = span;
    final item = log.item;
    final average = span.dailyAverage ?? 0;
    return SectionPanel(
      icon: Icons.show_chart,
      title: 'Amount',
      child: Column(
        children: [
          FigureRow('Total', item.amountLabel(span.total)),
          FigureRow('Daily average', switch (item.target) {
            // The target is for one day, and "some days per period" is not meant for every day.
            final target? when !log.isByPeriod => item.progressLabel(
              average,
              target,
            ),
            _ => item.amountLabel(average),
          }),
          if (previous.dailyAverage case final before?)
            FigureRow('Average in ${previous.title}', item.amountLabel(before)),
          const SizedBox(height: space16),
          if (span.period == Period.year)
            ValueBars(monthBars(span))
          else
            // A new month gets a new row, so it opens at its own start position.
            AmountMonth(key: ValueKey(first), log: log, month: first),
        ],
      ),
    );
  }
}

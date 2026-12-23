import 'package:habit_tracker/core/habit_counts.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/number_format.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:habit_tracker/features/habit/amount_month.dart';
import 'package:habit_tracker/features/habit/figure_row.dart';
import 'package:habit_tracker/features/habit/value_bars.dart';
import 'package:material_ui/material_ui.dart';

// The numbers of a numeric item in the month or year: the total, the average per scheduled day, and a bar per day or per month.
class AmountCard extends StatelessWidget {
  const AmountCard(this.span, {super.key});

  final LogSpan span;

  @override
  Widget build(BuildContext context) {
    final LogSpan(:log, :first) = span;
    return SectionPanel(
      icon: Icons.show_chart,
      title: 'Total ${log.item.unit}',
      child: Column(
        children: [
          FigureRow('Total', log.item.amountLabel(span.total)),
          FigureRow('Daily average', log.item.amountLabel(span.dailyAverage)),
          const SizedBox(height: space16),
          if (span.period == Period.year)
            ValueBars(monthBars(span, log.amountBetween))
          else
            // A new month gets a new row, so it opens at its own start position.
            AmountMonth(key: ValueKey(first), log: log, month: first),
        ],
      ),
    );
  }
}

import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_counts.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/widgets/arrow_header.dart';
import 'package:habit_tracker/core/widgets/section_band.dart';
import 'package:habit_tracker/core/widgets/segmented_bar.dart';
import 'package:habit_tracker/features/habit/done_bars.dart';
import 'package:material_ui/material_ui.dart';

// Times completed as bars, by week of a month, by month of a year or by year. The arrows move to the month or year before or after. All years fit on one chart, so they have no arrows.
class BarChartCard extends StatefulWidget {
  const BarChartCard(this.log, {super.key});

  final HabitLog log;

  @override
  State<BarChartCard> createState() => _BarChartCardState();
}

class _BarChartCardState extends State<BarChartCard> {
  var _period = Period.month;
  var _anchor = today();

  // A month for weeks, a year for months. The month of the year is kept, so switching back to weeks lands in the same month.
  void _move(int by) => setState(
    () => _anchor = DateUtils.addMonthsToMonthDate(
      _anchor,
      _period == Period.week ? by : by * 12,
    ),
  );

  String get _title => switch (_period) {
    Period.week => '${monthNames[_anchor.month - 1]} ${_anchor.year}',
    Period.month => '${_anchor.year}',
    Period.year => 'All years',
  };

  @override
  Widget build(BuildContext context) {
    final isPaged = _period != Period.year;
    return SectionBand(
      child: Column(
        spacing: space16,
        children: [
          ArrowHeader(
            title: _title,
            subtitle: 'Times completed',
            previousLabel: 'Previous period',
            nextLabel: 'Next period',
            onPrevious: isPaged ? () => _move(-1) : null,
            onNext: isPaged ? () => _move(1) : null,
          ),
          DoneBars(doneBars(widget.log, _period, _anchor)),
          SegmentedBar<Period>(
            items: [
              for (final period in Period.values)
                SegmentedBarItem(value: period, label: period.label),
            ],
            selected: _period,
            onSelected: (period) => setState(() => _period = period),
          ),
        ],
      ),
    );
  }
}

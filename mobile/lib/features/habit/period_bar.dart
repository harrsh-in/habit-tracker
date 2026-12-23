import 'package:habit_tracker/core/date_picker/date_picker_sheet.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/widgets/arrow_header.dart';
import 'package:habit_tracker/core/widgets/segmented_bar.dart';
import 'package:material_ui/material_ui.dart';

// The one choice that drives the Statistics tab: month or year, and which one. The arrows and the picker go back as far as the Home calendar, also before the start of the item (user choice), and end at its last day.
class PeriodBar extends StatelessWidget {
  const PeriodBar({
    required this.span,
    required this.onPeriod,
    required this.onDay,
    super.key,
  });

  final LogSpan span;
  final ValueChanged<Period> onPeriod;
  // Any day of the month or year to show.
  final ValueChanged<DateTime> onDay;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePickerSheet(
      context,
      initial: span.first,
      lastDate: span.log.last,
      unit: span.period == Period.year ? DateUnit.year : DateUnit.month,
    );
    if (picked != null) onDay(picked);
  }

  @override
  Widget build(BuildContext context) {
    final LogSpan(:log, :period, :first, :next, :title) = span;
    final unitName = period.label.toLowerCase();
    return Padding(
      padding: const EdgeInsets.fromLTRB(space12, space12, space12, space4),
      child: Column(
        spacing: space4,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: space12),
            child: SegmentedBar<Period>(
              items: [
                for (final option in [Period.month, Period.year])
                  SegmentedBarItem(value: option, label: option.label),
              ],
              selected: period,
              onSelected: onPeriod,
            ),
          ),
          ArrowHeader(
            title: title,
            previousLabel: 'Previous $unitName',
            nextLabel: 'Next $unitName',
            onTitleTap: () => _pick(context),
            onPrevious: first.isAfter(calendarStart)
                ? () => onDay(DateUtils.addDaysToDate(first, -1))
                : null,
            onNext: next.isAfter(log.last) ? null : () => onDay(next),
          ),
        ],
      ),
    );
  }
}

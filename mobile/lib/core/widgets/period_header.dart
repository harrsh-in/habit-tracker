import 'package:habit_tracker/core/date_picker/date_picker_sheet.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/usage_data/log_period.dart';
import 'package:habit_tracker/core/widgets/arrow_header.dart';
import 'package:material_ui/material_ui.dart';

// The shown month or year between two arrows. A tap on the title opens the picker. Both go back as far as the Home calendar and end at the month or year of [last].
class PeriodHeader extends StatelessWidget {
  const PeriodHeader({
    required this.period,
    required this.first,
    required this.last,
    required this.onDay,
    super.key,
  });

  final Period period;
  // The first day of the shown month or year.
  final DateTime first;
  final DateTime last;
  // Any day of the month or year to show.
  final ValueChanged<DateTime> onDay;

  void _show(DateTime day) {
    logPeriod(period, day);
    onDay(day);
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePickerSheet(
      context,
      initial: first,
      lastDate: last,
      unit: period == Period.year ? DateUnit.year : DateUnit.month,
    );
    if (picked != null) _show(picked);
  }

  @override
  Widget build(BuildContext context) {
    final unitName = period.label.toLowerCase();
    final next = period.after(first);
    return ArrowHeader(
      title: period.titleOf(first),
      previousLabel: 'Previous $unitName',
      nextLabel: 'Next $unitName',
      onTitleTap: () => _pick(context),
      onPrevious: first.isAfter(calendarStart)
          ? () => _show(DateUtils.addDaysToDate(first, -1))
          : null,
      onNext: next.isAfter(last) ? null : () => _show(next),
    );
  }
}

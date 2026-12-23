import 'dart:math';

import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/month_row.dart';
import 'package:habit_tracker/features/habit/amount_day.dart';
import 'package:material_ui/material_ui.dart';

// A bar for each day of [month], in a row that scrolls sideways. The tallest one is the best day of the month.
class AmountMonth extends StatelessWidget {
  const AmountMonth({required this.log, required this.month, super.key});

  final HabitLog log;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final best = [
      for (final MapEntry(key: date, value: amount) in log.amounts.entries)
        if (DateUtils.isSameMonth(DateTime.parse(date), month)) amount,
    ].fold(0.0, max);
    return MonthRow(
      month: month,
      focusDay: log.today,
      extent: tapTargetSize,
      anchor: 0.5,
      dayBuilder: (day) => AmountDay(
        day: day,
        amount: log.amounts[isoDate(day)] ?? 0,
        best: best,
        status: log.statusOn(day),
      ),
    );
  }
}

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/widgets/date_tile.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/month_row.dart';
import 'package:nudge/core/widgets/period_header.dart';
import 'package:nudge/features/today/log_day.dart';
import 'package:nudge/features/today/selected_date.dart';

const _cellWidth = 56.0;
const _height = 80.0;

// The month of the selected date: its selector, then its days in a row that scrolls sideways.
class DateStrip extends ConsumerWidget {
  const DateStrip({super.key});

  // How much larger the phone shows the weekday. The cells grow with it, so large text fits, but never shrink below the tap size. Measured on the smallest text, as Android enlarges it the most.
  double _textScale(BuildContext context) {
    const size = 12.0;
    return max(1, MediaQuery.textScalerOf(context).scale(size) / size);
  }

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final selected = widgetRef.watch(selectedDateProvider);
    final now = widgetRef.watch(todayProvider);
    final notifier = widgetRef.read(selectedDateProvider.notifier);
    final month = Period.month.startOf(selected);
    final textScale = _textScale(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: space8),
          child: PeriodHeader(
            period: Period.month,
            first: month,
            last: calendarEnd,
            onDay: notifier.selectMonth,
          ),
        ),
        SizedBox(
          height: _height * textScale,
          child: FadeOnChange(
            value: month,
            child: MonthRow(
              // Another month starts at its own place, with no glide.
              key: ValueKey(month),
              month: month,
              focusDay: selected,
              extent: _cellWidth * textScale,
              anchor: 0.5,
              dayBuilder: (day) => DateTile(
                selected: day == selected,
                today: day == now,
                margin: const EdgeInsets.symmetric(
                  horizontal: space4,
                  vertical: space6,
                ),
                onTap: () {
                  logDay(day, source: 'strip');
                  notifier.select(day);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: space4,
                  children: [
                    Text(
                      abbreviate(weekdayNames[day.weekday - 1]),
                      // No color when selected: the tile sets it.
                      style: captionStyle.copyWith(
                        color: day == selected ? null : context.colors.muted,
                      ),
                    ),
                    Text('${day.day}', style: headingStyle),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

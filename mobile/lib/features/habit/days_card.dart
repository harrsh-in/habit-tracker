import 'package:habit_tracker/core/app_icons.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/features/habit/section_panel.dart';
import 'package:habit_tracker/features/habit/timeline_month.dart';
import 'package:habit_tracker/features/habit/year_days.dart';
import 'package:material_ui/material_ui.dart';

// Every day of the month in a row that scrolls sideways, or every day of the year in a grid.
class DaysCard extends StatelessWidget {
  const DaysCard(this.span, {super.key});

  final LogSpan span;

  @override
  Widget build(BuildContext context) => SectionPanel(
    icon: calendarIcon,
    title: 'Days',
    child: span.period == Period.year
        ? YearDays(log: span.log, year: span.first.year)
        // A new month gets a new row, so it opens at its own start position.
        : TimelineMonth(
            key: ValueKey(span.first),
            log: span.log,
            month: span.first,
          ),
  );
}

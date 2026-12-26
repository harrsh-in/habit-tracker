import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/log_span.dart';
import 'package:nudge/core/period.dart';
import 'package:nudge/core/period_steps.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/swipe_steps.dart';
import 'package:nudge/features/habit/all_time_card.dart';
import 'package:nudge/features/habit/amount_card.dart';
import 'package:nudge/features/habit/days_card.dart';
import 'package:nudge/features/habit/period_bar.dart';
import 'package:nudge/features/habit/pro_lock.dart';
import 'package:nudge/features/habit/score_card.dart';
import 'package:nudge/features/habit/start_note.dart';

// The period bar over the cards of one month or year of [log].
class StatsCards extends StatelessWidget {
  const StatsCards({
    required this.log,
    required this.period,
    required this.day,
    required this.isLocked,
    required this.onPeriod,
    required this.onDay,
    super.key,
  });

  final HabitLog log;
  final Period period;
  // A day of the shown month or year. Null follows the last day that counts.
  final DateTime? day;
  // Only the bar shows then, so the user can go back to the other period.
  final bool isLocked;
  final ValueChanged<Period> onPeriod;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final HabitLog(:start, :last) = log;
    if (start.isAfter(last)) {
      return Center(child: Text(startsOn(start, last), style: rowStyle));
    }
    final span = LogSpan(
      log,
      period,
      clampDate(day ?? last, calendarStart, last),
    );
    final (:onPrevious, :onNext) = periodSteps(
      period: period,
      first: span.first,
      last: last,
      onDay: onDay,
    );
    final isNumeric = log.item.target != null;
    return ListView(
      children: [
        PeriodBar(span: span, onPeriod: onPeriod, onDay: onDay),
        if (isLocked)
          const ProLock('The Year view needs Nudge Pro.')
        else
          SwipeSteps(
            onPrevious: onPrevious,
            onNext: onNext,
            child: FadeOnChange(
              value: span.title,
              child: Column(
                children: [
                  if (span.first.isBefore(start)) StartNote(log),
                  ScoreCard(span),
                  // The bars of a numeric month already show each day and its status.
                  if (!isNumeric || period == Period.year) DaysCard(span),
                  if (isNumeric) AmountCard(span),
                  AllTimeCard(log),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

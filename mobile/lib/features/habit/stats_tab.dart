import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/log_span.dart';
import 'package:nudge/core/period_steps.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/load_error.dart';
import 'package:nudge/core/widgets/swipe_steps.dart';
import 'package:nudge/features/habit/all_time_card.dart';
import 'package:nudge/features/habit/amount_card.dart';
import 'package:nudge/features/habit/days_card.dart';
import 'package:nudge/features/habit/habit_log_provider.dart';
import 'package:nudge/features/habit/period_bar.dart';
import 'package:nudge/features/habit/score_card.dart';
import 'package:nudge/features/habit/start_note.dart';

// One month or year of the item. The bar on top drives every card below it, except All time, and scrolls away with them to leave room on small screens (user choice). A swipe over the cards does the same as its arrows.
class StatsTab extends ConsumerStatefulWidget {
  const StatsTab(this.item, {this.month, super.key});

  final ActionItem item;
  // The month to open on. Null is the last one that counts.
  final DateTime? month;

  @override
  ConsumerState<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends ConsumerState<StatsTab> {
  var _period = Period.month;

  // A day of the shown month or year. Null follows the last day that counts.
  late DateTime? _day = widget.month;

  void _showDay(DateTime day) => setState(() => _day = day);

  @override
  Widget build(BuildContext context) {
    final logAsync = ref.watch(habitLogProvider(widget.item));
    if (logAsync.hasError) return const LoadError();
    final log = logAsync.value;
    if (log == null) return const SizedBox.shrink();
    final HabitLog(:start, :last) = log;
    if (start.isAfter(last)) {
      return Center(child: Text(startsOn(start, last), style: rowStyle));
    }
    final span = LogSpan(
      log,
      _period,
      clampDate(_day ?? last, calendarStart, last),
    );
    final (:onPrevious, :onNext) = periodSteps(
      period: _period,
      first: span.first,
      last: last,
      onDay: _showDay,
    );
    final isNumeric = widget.item.target != null;
    return ListView(
      children: [
        PeriodBar(
          span: span,
          onPeriod: (period) {
            logEvent(UsageEvent.statsPeriodChanged, {'period': period.name});
            setState(() => _period = period);
          },
          onDay: _showDay,
        ),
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
                if (!isNumeric || _period == Period.year) DaysCard(span),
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/features/habit/all_time_card.dart';
import 'package:habit_tracker/features/habit/amount_card.dart';
import 'package:habit_tracker/features/habit/bar_chart_card.dart';
import 'package:habit_tracker/features/habit/days_card.dart';
import 'package:habit_tracker/features/habit/habit_log_provider.dart';
import 'package:habit_tracker/features/habit/longest_streak_card.dart';
import 'package:habit_tracker/features/habit/period_bar.dart';
import 'package:habit_tracker/features/habit/score_card.dart';
import 'package:habit_tracker/features/habit/start_note.dart';
import 'package:material_ui/material_ui.dart';

// One month or year of the item. The bar on top drives every card below it, except All time, and scrolls away with them to leave room on small screens (user choice).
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

  @override
  Widget build(BuildContext context) {
    final logAsync = ref.watch(habitLogProvider(widget.item));
    if (logAsync.hasError) return const LoadError();
    final log = logAsync.value;
    if (log == null) return const SizedBox.shrink();
    final HabitLog(:start, :last) = log;
    if (start.isAfter(last)) {
      return Center(
        child: Text('Starts on ${dateTitle(start, last)}', style: rowStyle),
      );
    }
    final span = LogSpan(
      log,
      _period,
      clampDate(_day ?? last, calendarStart, last),
    );
    return ListView(
      children: [
        PeriodBar(
          span: span,
          onPeriod: (period) => setState(() => _period = period),
          onDay: (day) => setState(() => _day = day),
        ),
        FadeOnChange(
          value: span.title,
          child: Column(
            children: [
              if (span.first.isBefore(start)) StartNote(log),
              ScoreCard(span),
              DaysCard(span),
              if (widget.item.target != null) AmountCard(span),
              BarChartCard(span),
              if (widget.item.kind == ActionKind.habit && span.steps.isNotEmpty)
                LongestStreakCard(span),
              AllTimeCard(log),
            ],
          ),
        ),
      ],
    );
  }
}

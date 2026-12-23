import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/features/habit/bar_chart_card.dart';
import 'package:habit_tracker/features/habit/completed_card.dart';
import 'package:habit_tracker/features/habit/habit_log_provider.dart';
import 'package:habit_tracker/features/habit/score_card.dart';
import 'package:habit_tracker/features/habit/status_donut.dart';
import 'package:habit_tracker/features/habit/streak_card.dart';
import 'package:habit_tracker/features/habit/timeline_strip.dart';
import 'package:material_ui/material_ui.dart';

// The counts, a month timeline and the charts of the item, with the score and streaks first for a habit only (user choice).
class StatsTab extends ConsumerWidget {
  const StatsTab(this.item, {super.key});

  final ActionItem item;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final logAsync = widgetRef.watch(habitLogProvider(item));
    if (logAsync.hasError) return const LoadError();
    final log = logAsync.value;
    if (log == null) return const SizedBox.shrink();
    return ListView(
      children: [
        if (item.kind == ActionKind.habit) ...[
          ScoreCard(log),
          StreakCard(log, showBest: true),
        ],
        CompletedCard(log),
        TimelineStrip(log),
        BarChartCard(log),
        StatusDonut(log),
      ],
    );
  }
}

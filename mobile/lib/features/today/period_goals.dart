import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/day/watch_period_goals.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/features/today/day_items.dart';
import 'package:nudge/features/today/selected_date.dart';

// [date] is the selected date the goals are about, to tell old goals from new ones while the next date loads.
final periodGoalsProvider =
    StreamProvider<({DateTime date, Map<String, PeriodGoal> goals})>((
      providerRef,
    ) {
      final date = providerRef.watch(selectedDateProvider);
      return watchPeriodGoals(
        providerRef.watch(databaseProvider),
        providerRef.watch(dayItemsProvider).value ?? const [],
        date: date,
        today: providerRef.watch(todayProvider),
      ).map((goals) => (date: date, goals: goals));
    });

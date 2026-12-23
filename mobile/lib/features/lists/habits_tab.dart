import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/core/widgets/empty_state.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/core/widgets/period_header.dart';
import 'package:habit_tracker/features/lists/habit_card.dart';
import 'package:habit_tracker/features/lists/habit_logs_provider.dart';
import 'package:material_ui/material_ui.dart';

// One card for each habit, all on the month picked at the top, which scrolls away with them as on the Statistics tab. The add button goes straight to a new habit, as the tab already says the kind.
class HabitsTab extends ConsumerStatefulWidget {
  const HabitsTab({super.key});

  @override
  ConsumerState<HabitsTab> createState() => _HabitsTabState();
}

class _HabitsTabState extends ConsumerState<HabitsTab> {
  // A day of the shown month. Null follows today.
  DateTime? _day;

  void _add() => context.push('/new?kind=${ActionKind.habit.name}');

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(habitLogsProvider);
    final logs = logsAsync.value;
    final now = ref.watch(todayProvider);
    final month = Period.month.startOf(_day ?? now);
    return Scaffold(
      body: logsAsync.hasError
          ? const LoadError()
          : logs == null
          ? null
          : logs.isEmpty
          ? EmptyState('No habits yet.', onAdd: _add)
          : ListView.separated(
              // Room at the end, so the add button never covers the last card.
              padding: const EdgeInsets.fromLTRB(
                space16,
                space8,
                space16,
                tapTargetSize + 2 * space16,
              ),
              itemCount: logs.length + 1,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? space4 : space12),
              itemBuilder: (_, index) {
                if (index == 0) {
                  return PeriodHeader(
                    period: Period.month,
                    first: month,
                    last: now,
                    onDay: (day) => setState(() => _day = day),
                  );
                }
                final log = logs[index - 1];
                return FadeOnChange(
                  key: ValueKey(log.item.actionId),
                  value: month,
                  child: HabitCard(log: log, month: month),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        // The add button of Today is still in the tree, and two buttons cannot share the default hero tag.
        heroTag: null,
        tooltip: 'New habit',
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/period_header.dart';
import 'package:nudge/features/plans/habit_card.dart';
import 'package:nudge/features/plans/items_view.dart';

// The habits or the recurring tasks, all on the month picked at the top.
class RepeatingTab extends ConsumerStatefulWidget {
  const RepeatingTab(this.kind, {super.key});

  final ActionKind kind;

  @override
  ConsumerState<RepeatingTab> createState() => _RepeatingTabState();
}

class _RepeatingTabState extends ConsumerState<RepeatingTab> {
  // A day of the shown month. Null follows today.
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(todayProvider);
    final month = Period.month.startOf(_day ?? now);
    return ItemsView(
      kind: widget.kind,
      header: PeriodHeader(
        period: Period.month,
        first: month,
        last: calendarEnd,
        onDay: (day) => setState(() => _day = day),
      ),
      cardBuilder: (log) => FadeOnChange(
        value: month,
        child: HabitCard(log: log, month: month),
      ),
    );
  }
}

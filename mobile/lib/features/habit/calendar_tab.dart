import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/date_picker/month_grid.dart';
import 'package:habit_tracker/core/date_picker/month_header.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/features/habit/habit_log_provider.dart';
import 'package:habit_tracker/features/habit/notes_card.dart';
import 'package:habit_tracker/features/habit/streak_card.dart';
import 'package:material_ui/material_ui.dart';

// A month of the habit with each day colored by its status, then the streak and
// the notes of that month.
class CalendarTab extends ConsumerStatefulWidget {
  const CalendarTab(this.item, {super.key});

  final ActionItem item;

  @override
  ConsumerState<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends ConsumerState<CalendarTab> {
  var _month = DateTime(today().year, today().month);

  void _move(int by) =>
      setState(() => _month = DateUtils.addMonthsToMonthDate(_month, by));

  @override
  Widget build(BuildContext context) {
    final log = ref.watch(habitLogProvider(widget.item)).value;
    if (log == null) return const SizedBox.shrink();
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          child: Column(
            children: [
              MonthHeader(
                month: _month,
                onPrevious: DateUtils.monthDelta(calendarStart, _month) > 0
                    ? () => _move(-1)
                    : null,
                onNext: DateUtils.monthDelta(_month, calendarEnd) > 0
                    ? () => _move(1)
                    : null,
              ),
              MonthGrid(
                month: _month,
                firstDate: calendarStart,
                lastDate: calendarEnd,
                statusOf: log.statusOn,
              ),
            ],
          ),
        ),
        StreakCard(log),
        NotesCard(log: log, month: _month),
      ],
    );
  }
}

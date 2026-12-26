import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/date_picker/date_picker_sheet.dart';
import 'package:nudge/core/date_picker/date_unit.dart';
import 'package:nudge/core/date_picker/month_grid.dart';
import 'package:nudge/core/date_picker/month_header.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/period.dart';
import 'package:nudge/core/period_steps.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/usage_data/log_period.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/status_sheet.dart';
import 'package:nudge/core/widgets/swipe_steps.dart';
import 'package:nudge/features/habit/habit_log_view.dart';
import 'package:nudge/features/habit/notes_card.dart';
import 'package:nudge/features/habit/pro_lock.dart';

// A month of the item with each day colored by its status, then the notes of that month. A tap on a day changes its status, a swipe shows another month.
class CalendarTab extends ConsumerStatefulWidget {
  const CalendarTab(this.item, {this.month, super.key});

  final ActionItem item;
  // The month to open on. Null is the current one.
  final DateTime? month;

  @override
  ConsumerState<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends ConsumerState<CalendarTab> {
  late var _month = Period.month.startOf(widget.month ?? today());

  // Any day of the month to show.
  void _show(DateTime day) =>
      setState(() => _month = Period.month.startOf(day));

  // Picks a month, starting from the months or the years.
  Future<void> _pick(DateUnit view) async {
    final picked = await showDatePickerSheet(
      context,
      initial: _month,
      unit: DateUnit.month,
      view: view,
    );
    if (picked == null || !mounted) return;
    logPeriod(Period.month, picked);
    _show(picked);
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(isProProvider)) {
      return const Center(child: ProLock('The calendar needs Nudge Pro.'));
    }
    final (:onPrevious, :onNext) = periodSteps(
      period: Period.month,
      first: _month,
      last: calendarEnd,
      onDay: _show,
    );

    return HabitLogView(
      item: widget.item,
      builder: (log) => ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(space12, space8, space12, 0),
            child: MonthHeader(
              month: _month,
              onMonthTap: () => _pick(DateUnit.month),
              onYearTap: () => _pick(DateUnit.year),
              onPrevious: onPrevious,
              onNext: onNext,
            ),
          ),
          SwipeSteps(
            onPrevious: onPrevious,
            onNext: onNext,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    space12,
                    0,
                    space12,
                    space16,
                  ),
                  child: MonthGrid(
                    month: _month,
                    firstDate: calendarStart,
                    lastDate: calendarEnd,
                    statusOf: log.statusOn,
                    // The days around the month show no status, so they take no tap.
                    canPick: (day) =>
                        DateUtils.isSameMonth(day, _month) && log.canMark(day),
                    onPick: (day) => changeStatus(context, ref, log, day),
                  ),
                ),
                FadeOnChange(
                  value: _month,
                  child: NotesCard(log: log, month: _month),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

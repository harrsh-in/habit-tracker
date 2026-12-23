import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/date_picker/date_picker_sheet.dart';
import 'package:habit_tracker/core/date_picker/month_grid.dart';
import 'package:habit_tracker/core/date_picker/month_header.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/load_error.dart';
import 'package:habit_tracker/core/widgets/status_sheet.dart';
import 'package:habit_tracker/core/widgets/swipe_steps.dart';
import 'package:habit_tracker/features/habit/habit_log_provider.dart';
import 'package:habit_tracker/features/habit/month_paging.dart';
import 'package:habit_tracker/features/habit/notes_card.dart';
import 'package:material_ui/material_ui.dart';

// A month of the item with each day colored by its status, then the notes of that month. A tap on a day changes its status, a swipe shows another month.
class CalendarTab extends ConsumerStatefulWidget {
  const CalendarTab(this.item, {this.month, super.key});

  final ActionItem item;
  // The month to open on. Null is the current one.
  final DateTime? month;

  @override
  ConsumerState<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends ConsumerState<CalendarTab>
    with MonthPaging<CalendarTab> {
  @override
  void initState() {
    super.initState();
    month = widget.month ?? month;
  }

  // Picks a month, starting from the months or the years.
  Future<void> _pick(DateUnit view) async {
    final picked = await showDatePickerSheet(
      context,
      initial: month,
      unit: DateUnit.month,
      view: view,
    );
    if (picked == null || !mounted) return;
    showMonth(DateTime(picked.year, picked.month));
  }

  @override
  Widget build(BuildContext context) {
    final logAsync = ref.watch(habitLogProvider(widget.item));
    if (logAsync.hasError) return const LoadError();
    final log = logAsync.value;
    if (log == null) return const SizedBox.shrink();
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(space12, space8, space12, 0),
          child: MonthHeader(
            month: month,
            onMonthTap: () => _pick(DateUnit.month),
            onYearTap: () => _pick(DateUnit.year),
            onPrevious: step(-1),
            onNext: step(1),
          ),
        ),
        SwipeSteps(
          onPrevious: step(-1),
          onNext: step(1),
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
                  month: month,
                  firstDate: calendarStart,
                  lastDate: calendarEnd,
                  statusOf: log.statusOn,
                  // The days around the month show no status, so they take no tap.
                  canPick: (day) =>
                      DateUtils.isSameMonth(day, month) && log.canMark(day),
                  onPick: (day) => changeStatus(context, ref, log, day),
                ),
              ),
              FadeOnChange(
                value: month,
                child: NotesCard(log: log, month: month),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

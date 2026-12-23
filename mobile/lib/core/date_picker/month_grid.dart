import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:habit_tracker/core/widgets/day_number.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:material_ui/material_ui.dart';

/// Weekday names and 6 rows of days for [month]. Always the same [height], so the sheet does not jump between months. Days of the months next to it have no fill and a muted number. Days outside [firstDate] to [lastDate] have a faint number and cannot be tapped.
///
/// With [statusOf] the grid shows how a habit did: a day with a status gets that status's color as fill and outline, and a day with none (null) has no tile.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.firstDate,
    required this.lastDate,
    this.selected,
    this.onPick,
    this.canPick,
    this.statusOf,
  });

  static const _weekdayRow = 32.0;
  static const height = _weekdayRow + 6 * dateTileRow;

  final DateTime month;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? selected;
  final ValueChanged<DateTime>? onPick;
  // Narrows the days that take a tap, with no change to their look. Null lets every day in the range take it.
  final bool Function(DateTime day)? canPick;
  final ItemStatus? Function(DateTime day)? statusOf;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final blanks = month.weekday - 1;
    final now = today();
    final pick = onPick;
    return Column(
      children: [
        SizedBox(
          height: _weekdayRow,
          child: Row(
            children: [
              for (final (weekdayIndex, name) in weekdayNames.indexed)
                Expanded(
                  child: Center(
                    child: Text(
                      abbreviate(name),
                      // Saturday and Sunday are brighter.
                      style: captionStyle.copyWith(
                        color: weekdayIndex < 5 ? colors.muted : colors.text,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        FadeOnChange(
          value: month,
          child: GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: dateTileRow,
            ),
            itemCount: 42,
            itemBuilder: (context, cellIndex) {
              final date = DateTime(
                month.year,
                month.month,
                cellIndex - blanks + 1,
              );
              final isEnabled = inRange(date, firstDate, lastDate);
              final isInMonth = date.month == month.month;
              final status = isInMonth ? statusOf?.call(date) : null;
              final style = status == null ? null : statusStyle(colors, status);
              return DateTile(
                selected: date == selected,
                today: date == now,
                filled: statusOf == null ? isInMonth : status != null,
                fill: style?.fill,
                outline: style?.color,
                textColor: !isEnabled
                    ? colors.faint
                    : isInMonth
                    ? null
                    : colors.muted,
                onTap:
                    isEnabled && pick != null && (canPick?.call(date) ?? true)
                    ? () => pick(date)
                    : null,
                child: DayNumber(date, status),
              );
            },
          ),
        ),
      ],
    );
  }
}

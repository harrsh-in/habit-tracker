import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/features/habit/year_day.dart';
import 'package:material_ui/material_ui.dart';

const _daysPerRow = 31;

// The whole year at once: a row per month, a small cell per day. Screen readers get the same facts from the counts and the bars.
class YearDays extends StatelessWidget {
  const YearDays({required this.log, required this.year, super.key});

  final HabitLog log;
  final int year;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Column(
      spacing: space4,
      children: [
        for (var month = 1; month <= monthNames.length; month++)
          Row(
            children: [
              SizedBox(
                width: 32,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    abbreviate(monthNames[month - 1]),
                    style: captionStyle.copyWith(color: context.colors.muted),
                  ),
                ),
              ),
              for (var day = 1; day <= _daysPerRow; day++)
                Expanded(
                  child: day <= DateUtils.getDaysInMonth(year, month)
                      ? YearDay(log.statusOn(DateTime(year, month, day)))
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    ),
  );
}

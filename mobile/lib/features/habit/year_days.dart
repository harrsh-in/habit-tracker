import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/features/habit/year_day.dart';

const _daysPerRow = 31;

// The whole year at once: a row per month, a small cell per day. Screen readers get the same facts from the counts.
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

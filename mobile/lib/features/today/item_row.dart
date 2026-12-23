import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/number_format.dart';
import 'package:nudge/core/priorities.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/item_icon.dart';
import 'package:nudge/core/widgets/meta_chip.dart';
import 'package:nudge/features/today/goal_chip.dart';
import 'package:nudge/features/today/mark_button.dart';
import 'package:nudge/features/today/time_chip.dart';

class ItemRow extends StatelessWidget {
  const ItemRow({
    super.key,
    required this.item,
    required this.day,
    required this.status,
    this.entry,
    this.goal,
    this.late = false,
  });

  final ActionItem item;
  final DateTime day;
  final ItemStatus status;
  // Holds the number of the day and the target it was judged by, for a numeric item.
  final Entry? entry;
  // Only for "some days per period".
  final PeriodGoal? goal;
  // A task that shows on a later day than its own [day].
  final bool late;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              sidePadding,
              space12,
              space8,
              space12,
            ),
            child: Row(
              spacing: rowGap,
              children: [
                ItemIcon(item.categoryId),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: space6,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: item.title,
                          children: [
                            if (entry case Entry(
                              :final amount?,
                              :final target?,
                            ))
                              TextSpan(
                                text: '  ${item.progressLabel(amount, target)}',
                                style: hintStyle.copyWith(
                                  color: context.colors.muted,
                                ),
                              ),
                          ],
                        ),
                        style: rowStyle,
                      ),
                      Wrap(
                        spacing: space6,
                        runSpacing: space4,
                        children: [
                          MetaChip(
                            item.priority == defaultPriority
                                ? item.kind.label
                                : '${item.kind.label} | ${priorityLabel(item.priority)}',
                            color: priorityColor(context.colors, item.priority),
                          ),
                          if (item.reminderValue case final value?)
                            TimeChip(value: value, day: day, status: status),
                          if (late)
                            MetaChip(
                              dueOn(day, today()),
                              color: status == ItemStatus.pending
                                  ? context.colors.failed
                                  : null,
                            ),
                          if (goal case final periodGoal?)
                            GoalChip(goal: periodGoal, day: day),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      MarkButton(item: item, day: day, status: status, entry: entry),
    ],
  );
}

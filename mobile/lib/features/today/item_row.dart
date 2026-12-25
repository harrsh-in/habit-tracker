import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/day/day_item.dart';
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
  const ItemRow(this.dayItem, {super.key});

  final DayItem dayItem;

  @override
  Widget build(BuildContext context) {
    final DayItem(:item, :day, :status, :goal, :isLate) = dayItem;
    return Row(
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
                              if (dayItem.entry case Entry(
                                :final amount?,
                                :final target?,
                              ))
                                TextSpan(
                                  text:
                                      '  ${item.progressLabel(amount, target)}',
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
                              color: priorityColor(
                                context.colors,
                                item.priority,
                              ),
                            ),
                            if (item.reminderValue case final value?)
                              TimeChip(
                                value: value,
                                day: day,
                                status: status,
                                goal: goal,
                              ),
                            if (isLate)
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
        MarkButton(dayItem),
      ],
    );
  }
}

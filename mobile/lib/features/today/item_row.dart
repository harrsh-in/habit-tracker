import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/limits.dart';
import 'package:habit_tracker/core/number_format.dart';
import 'package:habit_tracker/core/priorities.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/item_icon.dart';
import 'package:habit_tracker/core/widgets/meta_chip.dart';
import 'package:habit_tracker/features/today/status_disc.dart';
import 'package:habit_tracker/features/today/time_chip.dart';
import 'package:material_ui/material_ui.dart';

class ItemRow extends StatelessWidget {
  const ItemRow({
    super.key,
    required this.item,
    required this.status,
    this.entry,
  });

  final ActionItem item;
  final ItemStatus status;
  // Holds the number of the day and the target it was judged by, for a numeric item.
  final Entry? entry;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: sidePadding,
        vertical: space12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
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
                      if (entry case Entry(:final amount?, :final target?))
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
                      TimeChip(value: value, status: status),
                  ],
                ),
              ],
            ),
          ),
          StatusDisc(status),
        ],
      ),
    ),
  );
}

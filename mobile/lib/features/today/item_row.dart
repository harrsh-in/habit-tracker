import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/limits.dart';
import 'package:habit_tracker/core/reminder.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/features/today/item_icon.dart';
import 'package:habit_tracker/features/today/item_status.dart';
import 'package:habit_tracker/features/today/meta_chip.dart';
import 'package:habit_tracker/features/today/status_disc.dart';
import 'package:material_ui/material_ui.dart';

class ItemRow extends StatelessWidget {
  const ItemRow({super.key, required this.item, required this.status});

  final ActionItem item;
  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final time = item.scheduledTime;
    final reminder = Reminder.values.byName(item.reminder);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: sidePadding,
          vertical: 12,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: rowGap,
          children: [
            ItemIcon(item.category),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(item.title, style: rowStyle),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      MetaChip(kindLabels[item.kind]!),
                      if (item.priority != defaultPriority)
                        MetaChip('P${item.priority}'),
                      if (time != null)
                        MetaChip(
                          MaterialLocalizations.of(context).formatTimeOfDay(
                            timeFromDb(time),
                            alwaysUse24HourFormat:
                                MediaQuery.alwaysUse24HourFormatOf(context),
                          ),
                          icon: reminder == Reminder.none
                              ? null
                              : reminder.icon,
                        ),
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
}

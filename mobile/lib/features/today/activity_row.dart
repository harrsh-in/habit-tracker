import 'package:habit_tracker/core/activities.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/row_metrics.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/features/today/activity_label.dart';
import 'package:habit_tracker/features/today/status_disc.dart';
import 'package:material_ui/material_ui.dart';

const _railWidth = 1.0;

// One change on the timeline: the status it led to, what changed and when. The first change of a date has that date above it, and a line joins the changes of the same date. [newer] and [older] are the changes next to it.
class ActivityRow extends StatelessWidget {
  const ActivityRow({
    required this.item,
    required this.activity,
    required this.newer,
    required this.older,
    required this.today,
    super.key,
  });

  final ActionItem item;
  final Activity activity;
  final Activity? newer;
  final Activity? older;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final muted = hintStyle.copyWith(color: colors.muted);
    final changed = activity.changed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!DateUtils.isSameDay(changed, newer?.changed))
          Padding(
            padding: const EdgeInsets.only(bottom: space12),
            child: Semantics(
              header: true,
              child: Text(
                dateTitle(DateUtils.dateOnly(changed), today),
                style: muted,
              ),
            ),
          ),
        Stack(
          children: [
            if (DateUtils.isSameDay(changed, older?.changed))
              Positioned(
                left: (rowTileSize - _railWidth) / 2,
                top: rowTileSize,
                bottom: 0,
                width: _railWidth,
                child: ColoredBox(color: colors.border),
              ),
            MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: rowGap,
                children: [
                  StatusDisc(activity.status),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: space24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: space2,
                        children: [
                          Text(
                            activityLabel(item, activity, older),
                            style: rowStyle,
                          ),
                          Text(
                            TimeOfDay.fromDateTime(changed).format(context),
                            style: muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

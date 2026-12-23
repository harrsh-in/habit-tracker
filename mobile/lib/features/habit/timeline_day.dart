import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:habit_tracker/features/habit/status_shield.dart';
import 'package:material_ui/material_ui.dart';

const _marked = {
  ItemStatus.done,
  ItemStatus.inProgress,
  ItemStatus.failed,
  ItemStatus.skipped,
};

// One day of the timeline: a shield when the day has a result, then a dot on the axis and the day number, outlined on today.
class TimelineDay extends StatelessWidget {
  const TimelineDay({
    required this.day,
    required this.today,
    required this.status,
    super.key,
  });

  final DateTime day;
  final bool today;
  final ItemStatus? status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      spacing: space6,
      children: [
        SizedBox(
          height: largeIconSize,
          child: switch (status) {
            final result? when _marked.contains(result) => StatusShield(result),
            _ => null,
          },
        ),
        SizedBox(
          height: 6,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Divider(height: 1, color: colors.border),
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.border,
                ),
                child: const SizedBox.square(dimension: 6),
              ),
            ],
          ),
        ),
        // Today is outlined, as on the date strip of the Today screen.
        DateTile(
          onTap: null,
          today: today,
          filled: false,
          margin: const EdgeInsets.symmetric(horizontal: space4),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: space2),
            child: Text('${day.day}', style: captionStyle),
          ),
        ),
      ],
    );
  }
}

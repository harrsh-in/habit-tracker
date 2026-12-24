import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/date_tile.dart';
import 'package:nudge/features/habit/status_shield.dart';

const _marked = {ItemStatus.done, ItemStatus.failed, ItemStatus.skipped};

const _axisDotSize = 6.0;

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
          height: _axisDotSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Divider(height: 1, color: colors.border),
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.border,
                ),
                child: const SizedBox.square(dimension: _axisDotSize),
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

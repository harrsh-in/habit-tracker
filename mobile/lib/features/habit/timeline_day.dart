import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/features/habit/status_shield.dart';
import 'package:material_ui/material_ui.dart';

const _marked = {ItemStatus.done, ItemStatus.failed, ItemStatus.skipped};

// One day of the timeline: a shield when the day has a result, then a dot on
// the axis and the day number.
class TimelineDay extends StatelessWidget {
  const TimelineDay({required this.day, required this.status, super.key});

  final DateTime day;
  final ItemStatus? status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      spacing: 6,
      children: [
        SizedBox(
          height: 24,
          child: _marked.contains(status) ? StatusShield(status!) : null,
        ),
        SizedBox(
          height: 6,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Divider(height: 1, color: c.border),
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.border,
                ),
                child: const SizedBox.square(dimension: 6),
              ),
            ],
          ),
        ),
        Text('${day.day}', style: captionStyle),
      ],
    );
  }
}

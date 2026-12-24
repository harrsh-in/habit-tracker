import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/status_style.dart';

// One day of the year grid. Only a done day is filled; the others are outlined, so done and failed differ in shape too, not just in color. A day ahead or off the schedule is a quiet tile.
class YearDay extends StatelessWidget {
  const YearDay(this.status, {super.key});

  final ItemStatus? status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = switch (status) {
      null || ItemStatus.upcoming => null,
      final result => statusStyle(colors, result),
    };
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        margin: const EdgeInsets.all(0.5),
        decoration: BoxDecoration(
          color: status == ItemStatus.done
              ? style?.solid
              : style?.fill ?? colors.subtle,
          border: style == null ? null : Border.all(color: style.solid),
          borderRadius: BorderRadius.circular(space2),
        ),
      ),
    );
  }
}

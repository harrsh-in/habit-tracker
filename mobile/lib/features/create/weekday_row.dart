import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:material_ui/material_ui.dart';

// The 7 weekdays side by side, 1 (Monday) to 7. A tap picks a day or lets it go, with no dialog in between.
class WeekdayRow extends StatelessWidget {
  const WeekdayRow({required this.picked, required this.onToggle, super.key});

  final Set<int> picked;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(space12, 0, space12, space8),
    child: SizedBox(
      height: dateTileRow,
      child: Row(
        children: [
          for (final (index, name) in weekdayNames.indexed)
            Expanded(
              child: DateTile(
                selected: picked.contains(index + 1),
                onTap: () => onToggle(index + 1),
                // Shrinks large text, as 7 names must fit side by side.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    abbreviate(name),
                    style: captionStyle,
                    semanticsLabel: name,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

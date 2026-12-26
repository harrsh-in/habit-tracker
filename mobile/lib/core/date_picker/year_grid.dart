import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/date_picker/month_grid.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/date_tile.dart';

const _columns = 4;

// Every year from [firstYear] to [lastYear], built only when scrolled into view. Opens with [year] two rows from the top, or as near as the ends of the list allow.
class YearGrid extends StatefulWidget {
  const YearGrid({
    super.key,
    required this.year,
    required this.firstYear,
    required this.lastYear,
    required this.onPick,
  });

  final int year;
  final int firstYear;
  final int lastYear;
  final ValueChanged<int> onPick;

  @override
  State<YearGrid> createState() => _YearGridState();
}

class _YearGridState extends State<YearGrid> {
  late final _controller = ScrollController(
    initialScrollOffset: max(
      0,
      min(
        ((widget.year - widget.firstYear) ~/ _columns - 2) * dateTileRow,
        // The end of the list, as the years are as tall as the days.
        (_yearCount / _columns).ceil() * dateTileRow - MonthGrid.height,
      ),
    ),
  );

  int get _yearCount => widget.lastYear - widget.firstYear + 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GridView.builder(
    controller: _controller,
    padding: EdgeInsets.zero,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: _columns,
      mainAxisExtent: dateTileRow,
    ),
    itemCount: _yearCount,
    itemBuilder: (context, yearIndex) {
      final year = widget.firstYear + yearIndex;
      return DateTile(
        selected: year == widget.year,
        today: year == today().year,
        onTap: () => widget.onPick(year),
        child: Text('$year', style: rowStyle),
      );
    },
  );
}

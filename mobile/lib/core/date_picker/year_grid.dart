import 'dart:math';

import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:material_ui/material_ui.dart';

const _columns = 4;

// Every year from [firstYear] to [lastYear], built only when scrolled into view. Opens with [year] two rows from the top.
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
      ((widget.year - widget.firstYear) ~/ _columns - 2) * dateTileRow,
    ),
  );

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
    itemCount: widget.lastYear - widget.firstYear + 1,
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

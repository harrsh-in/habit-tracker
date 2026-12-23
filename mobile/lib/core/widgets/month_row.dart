import 'dart:math';

import 'package:material_ui/material_ui.dart';

// Every day of [month] in a row that scrolls sideways, each [extent] wide. The month of [today] opens with today at [anchor] of the width (0.5 the middle, 1 the end), or as near as the ends of the month allow. Other months open at their first day.
class MonthRow extends StatefulWidget {
  const MonthRow({
    required this.month,
    required this.today,
    required this.extent,
    required this.anchor,
    required this.dayBuilder,
    super.key,
  });

  final DateTime month;
  final DateTime today;
  final double extent;
  final double anchor;
  final Widget Function(DateTime day) dayBuilder;

  @override
  State<MonthRow> createState() => _MonthRowState();
}

class _MonthRowState extends State<MonthRow> {
  // Made on the first layout, when the width is known.
  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MonthRow(:today, :extent, :anchor, :dayBuilder) = widget;
    final DateTime(:year, :month) = widget.month;
    final count = DateUtils.getDaysInMonth(year, month);
    final index = DateUtils.isSameMonth(today, widget.month)
        ? today.day - 1
        : 0;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        controller: _controller ??= ScrollController(
          initialScrollOffset: max(
            0.0,
            min(
              (index + anchor) * extent - constraints.maxWidth * anchor,
              count * extent - constraints.maxWidth,
            ),
          ),
        ),
        child: Row(
          // Days can differ in height. Lined up at the top, they stay on one straight line.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var day = 1; day <= count; day++)
              SizedBox(
                width: extent,
                child: dayBuilder(DateTime(year, month, day)),
              ),
          ],
        ),
      ),
    );
  }
}

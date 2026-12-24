import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';

// Every day of [month] in a row that scrolls sideways, each [extent] wide. The month of [focusDay] opens with that day at [anchor] of the width (0.5 the middle, 1 the end), or as near as the ends of the month allow. Other months open at their first day. A new [focusDay] glides into place.
class MonthRow extends StatefulWidget {
  const MonthRow({
    required this.month,
    required this.focusDay,
    required this.extent,
    required this.anchor,
    required this.dayBuilder,
    super.key,
  });

  final DateTime month;
  final DateTime focusDay;
  final double extent;
  final double anchor;
  final Widget Function(DateTime day) dayBuilder;

  @override
  State<MonthRow> createState() => _MonthRowState();
}

class _MonthRowState extends State<MonthRow> {
  // Made on the first layout, when the width is known.
  ScrollController? _controller;

  // Where the row has to be scrolled to when it is [width] wide.
  double _offsetIn(double width) {
    final MonthRow(:month, :focusDay, :extent, :anchor) = widget;
    final index = DateUtils.isSameMonth(focusDay, month) ? focusDay.day - 1 : 0;
    return max(
      0,
      min(
        (index + anchor) * extent - width * anchor,
        _dayCount * extent - width,
      ),
    );
  }

  int get _dayCount =>
      DateUtils.getDaysInMonth(widget.month.year, widget.month.month);

  @override
  void didUpdateWidget(MonthRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = _controller;
    if (controller == null || oldWidget.focusDay == widget.focusDay) return;
    final offset = _offsetIn(controller.position.viewportDimension);
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.jumpTo(offset);
    } else {
      controller.animateTo(offset, duration: slideDuration, curve: motionCurve);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MonthRow(:extent, :dayBuilder) = widget;
    final DateTime(:year, :month) = widget.month;
    return LayoutBuilder(
      builder: (context, constraints) {
        // On a cold start Android can lay out one frame before it knows the size. The place of the day is not known then.
        if (constraints.maxWidth == 0) return const SizedBox.shrink();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          controller: _controller ??= ScrollController(
            initialScrollOffset: _offsetIn(constraints.maxWidth),
          ),
          child: Row(
            // Days can differ in height. Lined up at the top, they stay on one straight line.
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var day = 1; day <= _dayCount; day++)
                SizedBox(
                  width: extent,
                  child: dayBuilder(DateTime(year, month, day)),
                ),
            ],
          ),
        );
      },
    );
  }
}

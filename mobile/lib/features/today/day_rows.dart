import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/row_metrics.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:material_ui/material_ui.dart';

// The rows of one day with a hairline between them. A row that is added grows in and one that is deleted shrinks away, so the rows below it glide. A sliver.
class DayRows extends StatefulWidget {
  const DayRows({required this.items, required this.rowBuilder, super.key});

  final List<ActionItem> items;
  final Widget Function(ActionItem item) rowBuilder;

  @override
  State<DayRows> createState() => _DayRowsState();
}

class _DayRowsState extends State<DayRows> {
  final _listKey = GlobalKey<SliverAnimatedListState>();

  @override
  void didUpdateWidget(DayRows oldWidget) {
    super.didUpdateWidget(oldWidget);
    final list = _listKey.currentState;
    final oldIds = {for (final item in oldWidget.items) item.actionId};
    final newIds = {for (final item in widget.items) item.actionId};
    // From the end, so a removal does not move the rows still to be checked.
    for (final (index, item) in oldWidget.items.indexed.toList().reversed) {
      if (newIds.contains(item.actionId)) continue;
      list?.removeItem(
        index,
        (_, animation) => IgnorePointer(
          child: _row(index, item, animation, motionCurve.flipped),
        ),
        duration: slideDuration,
      );
    }
    for (final (index, item) in widget.items.indexed) {
      if (oldIds.contains(item.actionId)) continue;
      list?.insertItem(index, duration: slideDuration);
    }
  }

  Widget _row(
    int index,
    ActionItem item,
    Animation<double> animation,
    Curve curve,
  ) {
    final progress = animation.drive(CurveTween(curve: curve));
    return SizeTransition(
      sizeFactor: progress,
      child: FadeTransition(
        opacity: progress,
        child: Column(
          children: [
            if (index > 0) const Hairline(indent: rowDividerInset),
            widget.rowBuilder(item),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.only(top: space8, bottom: 88),
    sliver: SliverAnimatedList(
      key: _listKey,
      initialItemCount: widget.items.length,
      itemBuilder: (_, index, animation) =>
          _row(index, widget.items[index], animation, motionCurve),
    ),
  );
}

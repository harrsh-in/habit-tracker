import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/row_metrics.dart';
import 'package:nudge/core/widgets/hairline.dart';

// The rows of one day with a hairline between them. A row that is added grows in and one that is deleted shrinks away, so the rows below it glide. A row that moves does both. A sliver.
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
    final newItems = widget.items;
    final newIds = {for (final item in newItems) item.actionId};
    // What the list shows now, changed step by step into the new items.
    final shown = [...oldWidget.items];
    void remove(int index) {
      final item = shown.removeAt(index);
      _listKey.currentState?.removeItem(
        index,
        (_, animation) => IgnorePointer(
          child: _row(index, item, animation, motionCurve.flipped),
        ),
        duration: slideDuration,
      );
    }

    // From the end, so a removal does not move the rows still to be checked.
    for (var index = shown.length - 1; index >= 0; index--) {
      if (!newIds.contains(shown[index].actionId)) remove(index);
    }
    for (final (index, item) in newItems.indexed) {
      bool isAt(int place) =>
          place < shown.length && shown[place].actionId == item.actionId;
      if (isAt(index)) continue;
      // The row here moved down, and is added again at its new place.
      if (isAt(index + 1)) {
        remove(index);
        continue;
      }
      final oldIndex = shown.indexWhere(
        (other) => other.actionId == item.actionId,
      );
      if (oldIndex >= 0) remove(oldIndex);
      shown.insert(index, item);
      _listKey.currentState?.insertItem(index, duration: slideDuration);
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

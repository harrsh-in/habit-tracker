import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/features/create/growing_chip.dart';
import 'package:material_ui/material_ui.dart';

// The picked days as chips with a cross, then a "+" chip. A removed day stays in the row until its chip has shrunk away.
class DayChips extends StatefulWidget {
  const DayChips({
    required this.days,
    required this.label,
    required this.onRemove,
    required this.onAdd,
    super.key,
  });

  final List<int> days;
  final String Function(int) label;
  final ValueChanged<int> onRemove;
  final VoidCallback onAdd;

  @override
  State<DayChips> createState() => _DayChipsState();
}

class _DayChipsState extends State<DayChips> {
  // The picked days, plus the removed ones that are still shrinking.
  late var _shown = widget.days.toSet();
  // Days picked before the row opened show at full size. Later ones grow in.
  var _begin = 1.0;

  @override
  void didUpdateWidget(DayChips oldWidget) {
    super.didUpdateWidget(oldWidget);
    _shown = {..._shown, ...widget.days};
    _begin = 0;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        rowTextInset,
        space4,
        sidePadding,
        space8,
      ),
      child: Wrap(
        runSpacing: space8,
        children: [
          for (final day in Recurrence.sortDays(_shown))
            GrowingChip(
              key: ValueKey(day),
              visible: widget.days.contains(day),
              begin: _begin,
              onHidden: () => setState(() => _shown.remove(day)),
              // The gap is part of the chip, so it shrinks with it.
              child: Padding(
                padding: const EdgeInsets.only(right: space8),
                child: _Chip(
                  color: colors.highlightSoft,
                  onTap: () => widget.onRemove(day),
                  semantics: 'Remove ${widget.label(day)}',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: space6,
                    children: [
                      Text(
                        widget.label(day),
                        style: rowStyle.copyWith(color: colors.text),
                      ),
                      Icon(
                        Icons.close,
                        size: tinyIconSize,
                        color: colors.highlight,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          _Chip(
            color: colors.hairline,
            onTap: widget.onAdd,
            semantics: 'Add',
            child: Icon(Icons.add, size: smallIconSize, color: colors.text),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.color,
    required this.onTap,
    required this.semantics,
    required this.child,
  });

  final Color color;
  final VoidCallback onTap;
  final String semantics;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semantics,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: space12, vertical: 7),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(pillRadius),
        ),
        child: child,
      ),
    ),
  );
}

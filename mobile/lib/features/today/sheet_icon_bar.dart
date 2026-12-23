import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/hairline.dart';

// The foot of the entry sheet: one icon for each of [tabs].
class SheetIconBar extends StatelessWidget {
  const SheetIconBar({required this.tabs, required this.onSelect, super.key});

  final List<HabitTab> tabs;
  final ValueChanged<HabitTab> onSelect;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      children: [
        for (final (index, tab) in tabs.indexed) ...[
          if (index > 0) const Hairline(vertical: true),
          Expanded(
            child: Semantics(
              button: true,
              label: tab.label,
              child: ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(tab),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: space16),
                    child: Icon(tab.icon, size: largeIconSize),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:material_ui/material_ui.dart';

const _icons = {
  HabitTab.calendar: Icons.calendar_month_outlined,
  HabitTab.stats: Icons.bar_chart,
  HabitTab.edit: Icons.edit_outlined,
};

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
                    child: Icon(_icons[tab], size: largeIconSize),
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

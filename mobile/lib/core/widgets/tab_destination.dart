import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// One tab of the bottom bar. Its icon and label fade in the same time as the screen above it: NavigationBar on its own switches both at once.
class TabDestination extends StatelessWidget {
  const TabDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    super.key,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TweenAnimationBuilder(
      tween: ColorTween(end: selected ? colors.highlight : colors.muted),
      duration: slideDuration,
      curve: motionCurve,
      builder: (context, tint, _) => NavigationBarTheme(
        data: NavigationBarTheme.of(context).copyWith(
          labelTextStyle: WidgetStatePropertyAll(
            tinyStyle.copyWith(color: tint),
          ),
          iconTheme: WidgetStatePropertyAll(
            IconThemeData(size: rowIconSize, color: tint),
          ),
        ),
        child: NavigationDestination(
          icon: AnimatedSwitcher(
            duration: slideDuration,
            switchInCurve: motionCurve,
            child: Icon(
              selected ? selectedIcon : icon,
              key: ValueKey(selected),
            ),
          ),
          label: label,
        ),
      ),
    );
  }
}

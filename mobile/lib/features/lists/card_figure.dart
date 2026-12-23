import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// An icon and a number. [name] says what the number is, for screen readers.
class CardFigure extends StatelessWidget {
  const CardFigure({
    required this.icon,
    required this.name,
    required this.value,
    this.color,
    super.key,
  });

  final IconData icon;
  final String name;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    // Read on its own, not merged with the figure next to it.
    container: true,
    label: '$name $value',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: space4,
      children: [
        Icon(icon, size: smallIconSize, color: color),
        Text(value, style: labelStyle.copyWith(color: color)),
      ],
    ),
  );
}

import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:material_ui/material_ui.dart';

// A shield in the soft color of a status with its icon on top.
class StatusShield extends StatelessWidget {
  const StatusShield(this.status, {super.key});

  final ItemStatus status;

  @override
  Widget build(BuildContext context) {
    final style = statusStyle(context.colors, status);
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.shield, size: largeIconSize, color: style.fill),
        Icon(style.icon, size: tinyIconSize, color: style.color),
      ],
    );
  }
}

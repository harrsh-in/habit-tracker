import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/status_style.dart';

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

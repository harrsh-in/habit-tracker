import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/open_item.dart';
import 'package:nudge/core/widgets/haptic_icon_button.dart';

// The icon at the foot of a card that opens [item] on [tab] and [month].
class CardAction extends StatelessWidget {
  const CardAction({
    required this.item,
    required this.tab,
    this.month,
    super.key,
  });

  final ActionItem item;
  final HabitTab tab;
  final DateTime? month;

  @override
  Widget build(BuildContext context) => HapticIconButton(
    tooltip: tab.label,
    icon: tab.icon,
    size: rowIconSize,
    onPressed: () => openItem(GoRouter.of(context), item, tab, month: month),
  );
}

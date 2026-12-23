import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/open_item.dart';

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
  Widget build(BuildContext context) => IconButton(
    tooltip: tab.label,
    icon: Icon(tab.icon, size: rowIconSize),
    onPressed: withHaptic(
      () => openItem(GoRouter.of(context), item, tab, month: month),
    ),
  );
}

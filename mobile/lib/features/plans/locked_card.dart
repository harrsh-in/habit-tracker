import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/delete_action.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/haptic_icon_button.dart';
import 'package:nudge/core/widgets/tappable.dart';

// An item a Free user cannot open: only its title and a lock. A tap opens the paywall, and it can still be deleted.
class LockedCard extends ConsumerWidget {
  const LockedCard(this.item, {super.key});

  final ActionItem item;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final colors = context.colors;
    return Tappable(
      onTap: () => context.pushNamed(AppRoute.paywall.name),
      child: DecoratedBox(
        decoration: BoxDecoration(color: colors.surface, borderRadius: corners),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(space16, space8, space4, space8),
          child: Row(
            spacing: rowGap,
            children: [
              Icon(
                lockIcon,
                size: rowIconSize,
                color: colors.muted,
                semanticLabel: 'Locked',
              ),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: headingStyle.copyWith(color: colors.muted),
                ),
              ),
              HapticIconButton(
                tooltip: 'Delete',
                icon: deleteIcon,
                size: rowIconSize,
                onPressed: () => confirmDeleteAction(
                  context,
                  widgetRef.read(databaseProvider),
                  item,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

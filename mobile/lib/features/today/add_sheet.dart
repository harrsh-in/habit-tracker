import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/open_create.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/tappable.dart';

const _options = [
  (
    kind: ActionKind.habit,
    description: 'Repeats, and builds a streak. Such as reading.',
  ),
  (
    kind: ActionKind.recurring,
    description: 'Repeats, with no streak. Such as laundry.',
  ),
  (kind: ActionKind.oneOff, description: 'Once, on one date. Such as a bill.'),
];

Future<void> showAddSheet(BuildContext context) {
  logEvent(UsageEvent.addSheetOpened);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      // Scrolls with large text, or on a phone held sideways.
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: space12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in _options)
              Semantics(
                button: true,
                child: Tappable(
                  onTap: () {
                    Navigator.pop(sheetContext);
                    openCreate(context, option.kind);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: sidePadding,
                      vertical: space14,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: space2,
                      children: [
                        Text(option.kind.label, style: dialogTitleStyle),
                        Text(
                          option.description,
                          style: hintStyle.copyWith(
                            color: context.colors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

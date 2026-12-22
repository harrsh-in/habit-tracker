import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

const _options = [
  (
    kind: ActionKind.habit,
    description: 'Activity that repeats over time. It has detailed tracking and statistics.',
  ),
  (
    kind: ActionKind.recurring,
    description: 'Activity that repeats over time with basic statistics.',
  ),
  (
    kind: ActionKind.oneOff,
    description: 'Single instance activity without tracking or statistics.',
  ),
];

Future<void> showAddSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  builder: (sheetContext) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: space12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in _options)
            Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Navigator.pop(sheetContext);
                  if (ActionKind.creatable.contains(option.kind)) {
                    context.push('/new?kind=${option.kind.name}');
                  }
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
                        style: hintStyle.copyWith(color: context.colors.muted),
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

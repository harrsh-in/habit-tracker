import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

const _options = [
  (
    kind: habitKind,
    description: 'Activity that repeats over time. It has detailed tracking and statistics.',
  ),
  (
    kind: recurringKind,
    description: 'Activity that repeats over time with basic statistics.',
  ),
  (
    kind: oneOffKind,
    description: 'Single instance activity without tracking or statistics.',
  ),
];

Future<void> showAddSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  builder: (sheetContext) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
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
                  if (creatableKinds.containsKey(option.kind)) {
                    context.push('/new?kind=${option.kind}');
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: sidePadding,
                    vertical: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(kindLabels[option.kind]!, style: dialogTitleStyle),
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

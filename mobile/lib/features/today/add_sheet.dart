import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/open_create.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/hint_text.dart';
import 'package:nudge/core/widgets/sheet_body.dart';
import 'package:nudge/core/widgets/show_app_sheet.dart';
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
  return showAppSheet<void>(
    context,
    (sheetContext) =>
        SheetBody(padding: const EdgeInsets.symmetric(vertical: space12), [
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
                      HintText(option.description),
                    ],
                  ),
                ),
              ),
            ),
        ]),
  );
}

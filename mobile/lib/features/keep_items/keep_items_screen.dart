import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/pro/apply_item_locks.dart';
import 'package:nudge/core/pro/keep_choice.dart';
import 'package:nudge/core/row_metrics.dart';
import 'package:nudge/core/save_and_close.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/bottom_button_bar.dart';
import 'package:nudge/core/widgets/hairline.dart';
import 'package:nudge/core/widgets/heading.dart';
import 'package:nudge/core/widgets/hint_text.dart';
import 'package:nudge/core/widgets/leave_button.dart';
import 'package:nudge/core/widgets/load_error.dart';
import 'package:nudge/features/keep_items/keep_row.dart';

// Which items stay open once Pro has ended. It opens only before that (user choice).
class KeepItemsScreen extends ConsumerStatefulWidget {
  const KeepItemsScreen({super.key});

  @override
  ConsumerState<KeepItemsScreen> createState() => _KeepItemsScreenState();
}

class _KeepItemsScreenState extends ConsumerState<KeepItemsScreen>
    with SaveAndClose<KeepItemsScreen> {
  // Null until the user taps a row.
  Set<String>? _picked;

  @override
  Widget build(BuildContext context) {
    final choiceAsync = ref.watch(keepChoiceProvider);
    final choice = choiceAsync.value;
    final until = ref.watch(keepUntilProvider);
    final items = choice?.items ?? const <ActionItem>[];
    // An item can be deleted by a sync while the screen is open.
    final chosen = {
      for (final ActionItem(:actionId) in items)
        if ((_picked ?? choice?.kept ?? const {}).contains(actionId)) actionId,
    };
    final isFull = chosen.length >= freeItemLimit;
    return Scaffold(
      appBar: AppBar(leading: const LeaveButton(isClose: true)),
      bottomNavigationBar: choice == null
          ? null
          : BottomButtonBar(
              'Save',
              error: saveError,
              onPressed: () => saveAndClose(
                () => keepItems(ref.read(databaseProvider), chosen),
              ),
            ),
      body: SafeArea(
        child: choiceAsync.hasError
            ? const LoadError()
            : ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      sidePadding,
                      space12,
                      sidePadding,
                      space16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: space8,
                      children: [
                        const Heading(
                          'Keep $freeItemLimit items',
                          style: pageTitleStyle,
                        ),
                        if (choice != null && until != null) ...[
                          HintText(
                            'Nudge Pro ends ${fullDate(until)}. Then only these stay open. The rest stay saved, but locked.',
                          ),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              isFull
                                  ? '${chosen.length} of $freeItemLimit chosen. Clear one to pick another.'
                                  : '${chosen.length} of $freeItemLimit chosen',
                              style: rowStyle,
                            ),
                          ),
                        ] else if (choiceAsync.hasValue)
                          const HintText('There is nothing to choose now.'),
                      ],
                    ),
                  ),
                  const Hairline(),
                  for (final item in items)
                    if (chosen.contains(item.actionId) case final isKept) ...[
                      KeepRow(
                        item,
                        isKept: isKept,
                        onTap: isKept || !isFull
                            ? () => setState(
                                () => _picked = isKept
                                    ? chosen.difference({item.actionId})
                                    : chosen.union({item.actionId}),
                              )
                            : null,
                      ),
                      const Hairline(indent: rowDividerInset),
                    ],
                ],
              ),
      ),
    );
  }
}

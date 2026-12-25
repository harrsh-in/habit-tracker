import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/entry_sheet_header.dart';
import 'package:nudge/core/widgets/hairline.dart';
import 'package:nudge/core/widgets/load_error.dart';
import 'package:nudge/features/today/activity_row.dart';
import 'package:nudge/features/today/day_activities.dart';

Future<void> showActivitySheet(
  BuildContext context,
  ActionItem item,
  DateTime day,
) {
  logEvent(UsageEvent.activitySheetOpened, {'kind': item.kind.name});
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ActivitySheet(item: item, day: day),
  );
}

// Every change of the status or the number of an item on one day, as a timeline with the latest on top.
class _ActivitySheet extends ConsumerWidget {
  const _ActivitySheet({required this.item, required this.day});

  final ActionItem item;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final today = widgetRef.watch(todayProvider);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EntrySheetHeader(item: item, day: day),
          const Hairline(),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                sidePadding,
                space16,
                sidePadding,
                0,
              ),
              child: switch (widgetRef.watch(
                dayActivitiesProvider((actionId: item.actionId, day: day)),
              )) {
                AsyncValue(hasError: true) => const LoadError(),
                AsyncValue(value: []) => Padding(
                  padding: const EdgeInsets.only(bottom: space16),
                  child: Text(
                    'No activity for this day yet.',
                    style: rowStyle.copyWith(color: context.colors.muted),
                  ),
                ),
                AsyncValue(value: final activities?) => Column(
                  children: [
                    for (final (index, activity) in activities.indexed)
                      ActivityRow(
                        item: item,
                        activity: activity,
                        newer: index == 0 ? null : activities[index - 1],
                        older: activities.elementAtOrNull(index + 1),
                        today: today,
                      ),
                  ],
                ),
                _ => null,
              },
            ),
          ),
        ],
      ),
    );
  }
}

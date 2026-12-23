import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/number_format.dart';
import 'package:habit_tracker/core/save_or_tell.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/core/widgets/amount_dialog.dart';
import 'package:material_ui/material_ui.dart';

// The number of a numeric item on [day], in place of the Pending, Done and Fail cells: how far it is to the target, as text and as a bar in the color of the status. A tap edits the number, and the plus adds to it. A day ahead cannot be edited.
class AmountPanel extends ConsumerWidget {
  const AmountPanel({
    required this.item,
    required this.day,
    required this.entry,
    required this.target,
    this.onEdited,
    super.key,
  });

  final ActionItem item;
  final DateTime day;
  final Entry? entry;
  final double target;
  // Called just before a new number is saved.
  final VoidCallback? onEdited;

  // An empty field clears the number.
  Future<void> _edit(BuildContext context, WidgetRef widgetRef) async {
    final edited = await showAmountDialog(
      context,
      title: 'Enter number',
      confirmLabel: 'Save',
      unit: item.unit ?? '',
      hint: 'Target: ${item.amountLabel(target)}',
      initial: entry?.amount,
    );
    if (edited == null || !context.mounted) return;
    await _save(context, widgetRef, edited.amount);
  }

  // An empty field changes nothing.
  Future<void> _add(BuildContext context, WidgetRef widgetRef) async {
    final amount = entry?.amount ?? 0;
    final added = await showAmountDialog(
      context,
      title: 'Add more',
      confirmLabel: 'Add',
      unit: item.unit ?? '',
      hint: 'Now: ${item.progressLabel(amount, target)}',
    );
    if (added?.amount case final more? when context.mounted) {
      // Rounded as it is shown: 0.7 + 0.1 is a little under 0.8 and would miss a target of 0.8.
      await _save(
        context,
        widgetRef,
        double.parse(formatNumber(amount + more)),
      );
    }
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef widgetRef,
    double? amount,
  ) {
    final database = widgetRef.read(databaseProvider);
    final messenger = ScaffoldMessenger.of(context);
    onEdited?.call();
    return saveOrTell(
      messenger,
      () => saveAmount(
        database,
        item.actionId,
        day,
        amount: amount,
        target: target,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final colors = context.colors;
    final now = widgetRef.watch(todayProvider);
    final isFuture = day.isAfter(now);
    final status =
        ItemStatus.resultOf(entry, now) ?? ItemStatus.forDate(day, now);
    final (:icon, :color, fill: _) = statusStyle(colors, status);
    final amount = entry?.amount ?? 0;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            enabled: !isFuture,
            value: status.label,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isFuture ? null : () => _edit(context, widgetRef),
              child: Padding(
                padding: const EdgeInsets.all(sidePadding),
                child: Row(
                  spacing: rowGap,
                  children: [
                    Icon(icon, size: rowIconSize, color: color),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: space8,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: formatNumber(amount),
                              style: titleStyle,
                              children: [
                                TextSpan(
                                  text: ' of ${item.amountLabel(target)}',
                                  style: rowStyle.copyWith(color: colors.muted),
                                ),
                              ],
                            ),
                          ),
                          ExcludeSemantics(
                            child: TweenAnimationBuilder(
                              tween: Tween<double>(
                                end: (amount / target).clamp(0, 1),
                              ),
                              duration: slideDuration,
                              curve: motionCurve,
                              builder: (_, progress, _) =>
                                  LinearProgressIndicator(
                                    value: progress,
                                    minHeight: space6,
                                    color: color,
                                    backgroundColor: colors.hairline,
                                    borderRadius: BorderRadius.circular(
                                      tinyRadius,
                                    ),
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: space4),
          child: IconButton(
            tooltip: 'Add more',
            iconSize: largeIconSize,
            color: colors.highlight,
            disabledColor: colors.faint,
            onPressed: isFuture ? null : () => _add(context, widgetRef),
            icon: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}

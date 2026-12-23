import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/entries.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/number_format.dart';
import 'package:habit_tracker/core/status_style.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/core/widgets/amount_dialog.dart';
import 'package:material_ui/material_ui.dart';

// The number of a numeric item on [day], in place of the Pending, Done and Fail cells: how far it is to the target, as text and as a bar in the color of the status. A tap edits the number. A day ahead cannot be edited.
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

  Future<void> _edit(BuildContext context, WidgetRef widgetRef) async {
    final edited = await showAmountDialog(
      context,
      unit: item.unit ?? '',
      targetLabel: item.amountLabel(target),
      initial: entry?.amount,
    );
    if (edited == null || !context.mounted) return;
    final database = widgetRef.read(databaseProvider);
    onEdited?.call();
    await saveAmount(
      database,
      item.actionId,
      day,
      amount: edited.amount,
      target: target,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final colors = context.colors;
    final now = widgetRef.watch(todayProvider);
    final isFuture = day.isAfter(now);
    final status = ItemStatus.resultOf(entry) ?? ItemStatus.forDate(day, now);
    final (:icon, :color, fill: _) = statusStyle(colors, status);
    final amount = entry?.amount ?? 0;
    return Semantics(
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
                        builder: (_, progress, _) => LinearProgressIndicator(
                          value: progress,
                          minHeight: space6,
                          color: color,
                          backgroundColor: colors.hairline,
                          borderRadius: BorderRadius.circular(tinyRadius),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.edit_outlined,
                size: rowIconSize,
                color: isFuture ? colors.faint : colors.highlight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

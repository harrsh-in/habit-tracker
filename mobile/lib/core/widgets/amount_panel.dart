import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/edit_amount.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/number_format.dart';
import 'package:nudge/core/status_style.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/widgets/tappable.dart';

// The number of a numeric item on [day], in place of the Pending, Done and Fail cells: how far it is to the target, as text and as a bar in the accent, after the icon of the status. A tap edits the number. A day ahead cannot be edited.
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

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final colors = context.colors;
    final now = widgetRef.watch(todayProvider);
    final isFuture = day.isAfter(now);
    final status =
        ItemStatus.resultOf(entry, now) ?? ItemStatus.forDate(day, now);
    final (:icon, :color, solid: _, fill: _) = statusStyle(colors, status);
    final amount = entry?.amount ?? 0;
    return Semantics(
      button: true,
      enabled: !isFuture,
      value: status.label,
      child: Tappable(
        onTap: isFuture
            ? null
            : () => editAmount(
                context,
                widgetRef.read(databaseProvider),
                item: item,
                day: day,
                entry: entry,
                target: target,
                onEdited: onEdited,
              ),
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
                          color: colors.highlight,
                          backgroundColor: colors.highlightSoft,
                          borderRadius: BorderRadius.circular(tinyRadius),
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
    );
  }
}

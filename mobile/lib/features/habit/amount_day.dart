import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/number_format.dart';
import 'package:nudge/core/status_style.dart';
import 'package:nudge/core/text_styles.dart';

const _barArea = 120.0;

// The number of one day: a bar in the color of its status, as tall as its share of [best], with the number above it (none for an empty day) and the date below.
class AmountDay extends StatelessWidget {
  const AmountDay({
    required this.day,
    required this.amount,
    required this.best,
    required this.status,
    super.key,
  });

  final DateTime day;
  final double amount;
  final double best;
  final ItemStatus? status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final result = status;
    return Column(
      children: [
        Text(amount > 0 ? compactNumber(amount) : '', style: captionStyle),
        const SizedBox(height: space4),
        Container(
          height: _barArea,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.hairline)),
          ),
          child: amount > 0 && result != null
              ? Container(
                  width: barWidth,
                  height: _barArea * amount / best,
                  decoration: BoxDecoration(
                    color: statusStyle(colors, result).color,
                    borderRadius: barRadius,
                  ),
                )
              : null,
        ),
        const SizedBox(height: space6),
        Text(
          '${day.day}',
          style: captionStyle.copyWith(color: colors.muted),
          semanticsLabel: dayLabel(day, status),
        ),
      ],
    );
  }
}

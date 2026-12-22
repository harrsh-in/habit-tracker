import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:material_ui/material_ui.dart';

// Month name over the year, with an arrow on each side. A null [onPrevious] or
// [onNext] disables that arrow. The month and the year are separate buttons:
// [onMonthTap] and [onYearTap].
class MonthHeader extends StatelessWidget {
  const MonthHeader({
    super.key,
    required this.month,
    required this.onMonthTap,
    required this.onYearTap,
    this.onPrevious,
    this.onNext,
  });

  final DateTime month;
  final VoidCallback onMonthTap;
  final VoidCallback onYearTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  Widget _title(String text, TextStyle style, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(text, style: style),
        ),
      );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: 'Previous month',
        icon: const Icon(Icons.chevron_left),
        onPressed: onPrevious,
      ),
      Expanded(
        child: Column(
          children: [
            _title(
              monthNames[month.month - 1],
              const TextStyle(fontSize: 18),
              onMonthTap,
            ),
            _title(
              '${month.year}',
              TextStyle(fontSize: 14, color: context.colors.muted),
              onYearTap,
            ),
          ],
        ),
      ),
      IconButton(
        tooltip: 'Next month',
        icon: const Icon(Icons.chevron_right),
        onPressed: onNext,
      ),
    ],
  );
}

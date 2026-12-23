import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/widgets/arrow_header.dart';
import 'package:material_ui/material_ui.dart';

// Month name over the year, with an arrow on each side. A null [onPrevious] or [onNext] disables that arrow. The month and the year are separate buttons: [onMonthTap] and [onYearTap] (plain text when null).
class MonthHeader extends StatelessWidget {
  const MonthHeader({
    super.key,
    required this.month,
    this.arrowUnit = 'month',
    this.onMonthTap,
    this.onYearTap,
    this.onPrevious,
    this.onNext,
  });

  final DateTime month;
  // What one arrow tap moves, for its tooltip: "Previous month".
  final String arrowUnit;
  final VoidCallback? onMonthTap;
  final VoidCallback? onYearTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => ArrowHeader(
    title: monthNames[month.month - 1],
    subtitle: '${month.year}',
    previousLabel: 'Previous $arrowUnit',
    nextLabel: 'Next $arrowUnit',
    onTitleTap: onMonthTap,
    onSubtitleTap: onYearTap,
    onPrevious: onPrevious,
    onNext: onNext,
  );
}

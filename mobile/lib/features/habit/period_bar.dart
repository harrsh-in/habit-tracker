import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/log_span.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/widgets/period_header.dart';
import 'package:nudge/core/widgets/segmented_bar.dart';

// The one choice that drives the Statistics tab: month or year, and which one. It goes back before the start of the item too (user choice), and ends at its last day.
class PeriodBar extends StatelessWidget {
  const PeriodBar({
    required this.span,
    required this.onPeriod,
    required this.onDay,
    super.key,
  });

  final LogSpan span;
  final ValueChanged<Period> onPeriod;
  // Any day of the month or year to show.
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(space12, space12, space12, space4),
    child: Column(
      spacing: space4,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: space12),
          child: SegmentedBar<Period>(
            items: [
              for (final option in [Period.month, Period.year])
                SegmentedBarItem(value: option, label: option.label),
            ],
            selected: span.period,
            onSelected: onPeriod,
          ),
        ),
        PeriodHeader(
          period: span.period,
          first: span.first,
          last: span.log.last,
          onDay: onDay,
        ),
      ],
    ),
  );
}

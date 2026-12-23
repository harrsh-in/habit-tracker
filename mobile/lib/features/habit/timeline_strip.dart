import 'package:habit_tracker/core/date_picker/month_header.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/month_paging.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/section_band.dart';
import 'package:habit_tracker/features/habit/timeline_month.dart';
import 'package:material_ui/material_ui.dart';

// One month of the habit in a row that scrolls sideways, this month to start with. The arrows change the month.
class TimelineStrip extends StatefulWidget {
  const TimelineStrip(this.log, {super.key});

  final HabitLog log;

  @override
  State<TimelineStrip> createState() => _TimelineStripState();
}

class _TimelineStripState extends State<TimelineStrip>
    with MonthPaging<TimelineStrip> {
  @override
  Widget build(BuildContext context) => SectionBand(
    child: Column(
      spacing: space16,
      children: [
        MonthHeader(month: month, onPrevious: step(-1), onNext: step(1)),
        // A new month gets a new row, so it opens at its own start position.
        FadeOnChange(
          value: month,
          child: TimelineMonth(
            key: ValueKey(month),
            log: widget.log,
            month: month,
          ),
        ),
      ],
    ),
  );
}

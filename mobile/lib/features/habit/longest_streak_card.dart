import 'package:habit_tracker/core/app_icons.dart';
import 'package:habit_tracker/core/log_span.dart';
import 'package:habit_tracker/core/streak.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:material_ui/material_ui.dart';

// The longest streak inside the month or year. A run that goes over its edge counts only the part inside.
class LongestStreakCard extends StatelessWidget {
  const LongestStreakCard(this.span, {super.key});

  final LogSpan span;

  @override
  Widget build(BuildContext context) => SectionPanel(
    icon: streakIcon,
    title: 'Longest streak in ${span.title}',
    child: Text(
      stepLabel(span.log, streak(span.steps).best).toUpperCase(),
      style: titleStyle,
    ),
  );
}

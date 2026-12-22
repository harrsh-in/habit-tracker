import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/habit_score.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:material_ui/material_ui.dart';

// The habit score, 0 to 100, as a ring with the number in the middle.
class ScoreCard extends StatelessWidget {
  const ScoreCard(this.log, {super.key});

  final HabitLog log;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final score = habitScore(log);
    return SectionPanel(
      icon: Icons.emoji_events_outlined,
      title: 'Habit score',
      child: SizedBox.square(
        dimension: 160,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: score / 100,
              strokeWidth: 12,
              strokeCap: StrokeCap.round,
              color: colors.highlight,
              backgroundColor: colors.hairline,
            ),
            Center(child: Text('$score', style: displayStyle)),
          ],
        ),
      ),
    );
  }
}

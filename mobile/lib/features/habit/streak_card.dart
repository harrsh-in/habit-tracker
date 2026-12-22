import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/streak.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:material_ui/material_ui.dart';

// The current streak, and with [showBest] the best one next to it.
class StreakCard extends StatelessWidget {
  const StreakCard(this.log, {this.showBest = false, super.key});

  final HabitLog log;
  final bool showBest;

  @override
  Widget build(BuildContext context) {
    final (:current, :best) = streak(log);
    return SectionPanel(
      icon: Icons.link,
      title: 'Streak',
      child: showBest
          ? IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: _Value('Current', streakLabel(log, current))),
                  const Hairline(vertical: true),
                  Expanded(child: _Value('Best', streakLabel(log, best))),
                ],
              ),
            )
          : _Value(null, streakLabel(log, current)),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.label, this.text);

  final String? label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      spacing: space4,
      children: [
        if (label case final labelText?)
          Text(labelText, style: labelStyle.copyWith(color: colors.muted)),
        Text(text, style: titleStyle.copyWith(color: colors.highlight)),
      ],
    );
  }
}

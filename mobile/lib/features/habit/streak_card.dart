import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/streak.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/core/widgets/section_panel.dart';
import 'package:material_ui/material_ui.dart';

// The current streak, green while it runs, and with [showBest] the best one next to it.
class StreakCard extends StatelessWidget {
  const StreakCard(this.log, {this.showBest = false, super.key});

  final HabitLog log;
  final bool showBest;

  @override
  Widget build(BuildContext context) {
    final (:current, :best) = streak(log);
    final currentText = streakLabel(log, current);
    final currentColor = current > 0 ? context.colors.done : null;
    return SectionPanel(
      icon: Icons.link,
      title: 'Streak',
      child: showBest
          ? IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _Value(
                      currentText,
                      label: 'Current',
                      color: currentColor,
                    ),
                  ),
                  const Hairline(vertical: true),
                  Expanded(
                    child: _Value(streakLabel(log, best), label: 'Best'),
                  ),
                ],
              ),
            )
          : _Value(currentText, color: currentColor),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.text, {this.label, this.color});

  final String text;
  final String? label;
  // Null is the normal text color.
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    spacing: space4,
    children: [
      if (label case final labelText?)
        Text(
          labelText,
          style: labelStyle.copyWith(color: context.colors.muted),
        ),
      Text(text, style: titleStyle.copyWith(color: color)),
    ],
  );
}

import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// Says why a month or year is empty, or empty at first: the item had not started yet.
class StartNote extends StatelessWidget {
  const StartNote(this.log, {super.key});

  final HabitLog log;

  @override
  Widget build(BuildContext context) {
    final HabitLog(:start, :today) = log;
    final day = start == today ? 'today' : 'on ${dateTitle(start, today)}';
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: sidePadding,
        vertical: space8,
      ),
      child: Text(
        'Started $day. There is nothing to show before that.',
        textAlign: TextAlign.center,
        style: hintStyle.copyWith(color: context.colors.muted),
      ),
    );
  }
}

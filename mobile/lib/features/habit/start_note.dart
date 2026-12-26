import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/hint_text.dart';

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
      child: HintText(
        'Started $day. There is nothing to show before that.',
        textAlign: TextAlign.center,
      ),
    );
  }
}

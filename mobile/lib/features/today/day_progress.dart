import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/day/progress_label.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/reveal.dart';

// "3 of 6 done" above the list, or "All done for today".
class DayProgress extends StatelessWidget {
  const DayProgress(this.statuses, {required this.isToday, super.key});

  final List<ItemStatus> statuses;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final label = progressLabel(statuses, isToday: isToday);
    final isAllDone = label == allDoneLabel;
    return Reveal(
      child: label == null
          ? null
          : Padding(
              padding: const EdgeInsets.fromLTRB(
                sidePadding,
                space8,
                sidePadding,
                0,
              ),
              child: FadeOnChange(
                value: isAllDone,
                child: Text(
                  label,
                  style: hintStyle.copyWith(
                    color: isAllDone
                        ? context.colors.done
                        : context.colors.muted,
                  ),
                ),
              ),
            ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/reveal.dart';

// "3 of 6 done" above the list, or "All done for today". Skipped items are left out, as in the habit score. Hidden with nothing to count, and on a day ahead, where nothing can be done yet.
class DayProgress extends StatelessWidget {
  const DayProgress(this.statuses, {required this.isToday, super.key});

  final List<ItemStatus> statuses;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final counted = statuses.where((status) => status != ItemStatus.skipped);
    final done = counted.where((status) => status == ItemStatus.done).length;
    final isAllDone = isToday && done == counted.length;
    return Reveal(
      child: counted.isEmpty || counted.contains(ItemStatus.upcoming)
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
                  isAllDone
                      ? 'All done for today'
                      : '$done of ${counted.length} done',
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

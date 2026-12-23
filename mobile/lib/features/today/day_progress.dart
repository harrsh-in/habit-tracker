import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/reveal.dart';
import 'package:material_ui/material_ui.dart';

// "3 of 6 done" above the list. Skipped items are left out, as in the habit score. Hidden with nothing to count, and on a day ahead, where nothing can be done yet.
class DayProgress extends StatelessWidget {
  const DayProgress(this.statuses, {super.key});

  final List<ItemStatus> statuses;

  @override
  Widget build(BuildContext context) {
    final counted = statuses.where((status) => status != ItemStatus.skipped);
    final done = counted.where((status) => status == ItemStatus.done).length;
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
              child: Text(
                '$done of ${counted.length} done',
                style: hintStyle.copyWith(color: context.colors.muted),
              ),
            ),
    );
  }
}

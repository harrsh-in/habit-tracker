import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/habit_log.dart';
import 'package:nudge/core/item_status.dart';

extension OpenDays on HabitLog {
  // Whether the item is still to do on [day], so a reminder makes sense.
  bool isOpenOn(DateTime day) =>
      isPlannedOn(day) &&
      switch (statusOn(day)) {
        ItemStatus.pending || ItemStatus.upcoming => true,
        _ => false,
      };

  // Whether the item belongs to the plan of [day], done or not. A one-off task has only its start date. "Some days per period" is on every day until the period has enough done days (user choice).
  bool isPlannedOn(DateTime day) => switch (statusOn(day)) {
    null => false,
    _ when item.kind == ActionKind.oneOff => day == start,
    ItemStatus.upcoming when isByPeriod => isGoalOpen(day),
    _ => true,
  };
}

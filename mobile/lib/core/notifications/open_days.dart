import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/habit_log.dart';
import 'package:habit_tracker/core/item_status.dart';

extension OpenDays on HabitLog {
  // Whether the item is still to do on [day], so a reminder makes sense.
  bool isOpenOn(DateTime day) =>
      isPlannedOn(day) &&
      switch (statusOn(day)) {
        ItemStatus.pending || ItemStatus.upcoming => true,
        // A started day needs no reminder once its period has enough done days.
        ItemStatus.inProgress => !isByPeriod || isGoalOpen(day),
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

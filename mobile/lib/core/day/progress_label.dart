import 'package:nudge/core/item_status.dart';

const allDoneLabel = 'All done for today';

// "3 of 6 done". Skipped items are left out, as in the habit score. Null with nothing to count, and on a day ahead, where nothing can be done yet.
String? progressLabel(Iterable<ItemStatus> statuses, {required bool isToday}) {
  final counted = statuses.where((status) => status != ItemStatus.skipped);
  if (counted.isEmpty || counted.contains(ItemStatus.upcoming)) return null;
  final done = counted.where((status) => status == ItemStatus.done).length;
  return isToday && done == counted.length
      ? allDoneLabel
      : '$done of ${counted.length} done';
}

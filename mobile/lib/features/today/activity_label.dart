import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:habit_tracker/core/number_format.dart';
import 'package:habit_tracker/core/status_style.dart';

// "3 to 5 km" when the number changed, else "Pending to Done". [older] is the change before it, null for the first one of the day.
String activityLabel(ActionItem item, Activity activity, Activity? older) {
  final amount = older?.amount ?? 0;
  final status = older?.status ?? ItemStatus.pending;
  return activity.amount == amount
      ? '${statusNames[status]} to ${statusNames[activity.status]}'
      : '${formatNumber(amount)} to ${item.amountLabel(activity.amount)}';
}

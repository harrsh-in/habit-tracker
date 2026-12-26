import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/dates.dart';

enum Reminder {
  none("Don't remind", Icons.notifications_off_outlined),
  notification('Notification', reminderIcon),
  alarm('Alarm', alarmIcon);

  const Reminder(this.label, this.icon);

  final String label;
  final IconData icon;
}

typedef ReminderValue = ({TimeOfDay time, Reminder reminder});

extension ItemReminder on ActionItem {
  // The time and reminder of the item, or null when it has no time.
  ReminderValue? get reminderValue => switch (scheduledTime) {
    final time? => (time: timeFromDb(time), reminder: reminder),
    null => null,
  };

  // The same, only when it has a reminder to plan.
  ReminderValue? get activeReminder =>
      reminder == Reminder.none ? null : reminderValue;
}

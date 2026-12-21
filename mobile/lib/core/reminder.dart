import 'package:material_ui/material_ui.dart';

enum Reminder {
  none("Don't remind", Icons.notifications_off_outlined),
  notification('Notification', Icons.notifications_outlined),
  alarm('Alarm', Icons.alarm);

  const Reminder(this.label, this.icon);

  final String label;
  final IconData icon;
}

typedef ReminderValue = ({TimeOfDay time, Reminder reminder});

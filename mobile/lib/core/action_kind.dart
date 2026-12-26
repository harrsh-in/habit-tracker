import 'package:nudge/core/habit_score.dart';

// Stored by name in the `kind` column of the actions table.
enum ActionKind {
  habit('Habit'),
  recurring('Recurring task'),
  oneOff('Task');

  const ActionKind(this.label);

  final String label;

  // The label inside a sentence: "Delete habit?".
  String get noun => label.toLowerCase();

  // What depends on the kind, on the screens of one item.
  String formTitle({required bool isNew}) => '${isNew ? 'New' : 'Edit'} $noun';
  String get startLabel => this == oneOff ? 'Date' : 'Start';
  String get reminderCaption =>
      this == oneOff ? 'Reminders' : 'Reminders for all days';
  String get scoreTitle => this == habit ? habitScoreLabel : 'Results';

  // Kinds the form can switch between. A one-off task does not repeat, so it stays a task.
  static const repeating = [habit, recurring];
}

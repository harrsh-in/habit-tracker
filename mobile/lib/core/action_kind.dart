// Stored by name in the `kind` column of the actions table.
enum ActionKind {
  habit('Habit'),
  recurring('Recurring task'),
  oneOff('Task');

  const ActionKind(this.label);

  final String label;

  // The label inside a sentence: "Delete habit?".
  String get noun => label.toLowerCase();

  // Kinds the form can switch between. A one-off task does not repeat, so it stays a task.
  static const repeating = [habit, recurring];
}

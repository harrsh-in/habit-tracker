// Values stored in the `status` column of the actions table.
const activeStatus = 'active';

// Values stored in the `value_type` column.
const yesNoValueType = 'yes_no';
const numericValueType = 'numeric';

// Stored by name in the `kind` column of the actions table.
enum ActionKind {
  habit('Habit'),
  recurring('Recurring task'),
  oneOff('Task');

  const ActionKind(this.label);

  final String label;

  // Kinds the form can switch between. A one-off task does not repeat, so it stays a task.
  static const repeating = [habit, recurring];
}

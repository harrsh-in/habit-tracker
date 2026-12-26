// The kinds of repeat rule.
enum RepeatType {
  daily('Every day'),
  weekdays('Specific days of the week'),
  monthDates('Specific dates of the month'),
  yearly('Specific dates of the year'),
  times('Some days per period');

  const RepeatType(this.label);

  final String label;
}

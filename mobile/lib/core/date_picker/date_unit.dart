// What the picker returns, and the grid that shows it.
enum DateUnit {
  day('TODAY'),
  month('THIS MONTH'),
  year('THIS YEAR');

  const DateUnit(this.nowLabel);

  // The button that picks the current one.
  final String nowLabel;
}

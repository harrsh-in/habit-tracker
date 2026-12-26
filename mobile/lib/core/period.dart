import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:nudge/core/dates.dart';

// A span that days are counted in.
enum Period {
  week('Week', 7),
  month('Month', 31),
  year('Year', 365);

  const Period(this.label, this.max);

  final String label;
  final int max;

  // The label inside a sentence: "3 days per week".
  String get unit => label.toLowerCase();

  // First day of the period that holds [date]. Weeks start on Monday.
  DateTime startOf(DateTime date) => switch (this) {
    week => DateUtils.addDaysToDate(date, 1 - date.weekday),
    month => DateTime(date.year, date.month),
    year => DateTime(date.year),
  };

  // First day of the period after the one that starts on [start].
  DateTime after(DateTime start) => switch (this) {
    week => DateUtils.addDaysToDate(start, 7),
    month => DateTime(start.year, start.month + 1),
    year => DateTime(start.year + 1),
  };

  // "December 2026" or "2026". A week has no title of its own.
  String titleOf(DateTime date) => this == year
      ? '${date.year}'
      : '${monthNames[date.month - 1]} ${date.year}';
}

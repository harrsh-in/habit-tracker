import 'package:nudge/core/database.dart';

// The dates of an item, which the database keeps as text.
extension ItemDates on ActionItem {
  DateTime get start => DateTime.parse(startDate);

  // Null when it has no end.
  DateTime? get end => switch (endDate) {
    final date? => DateTime.parse(date),
    null => null,
  };
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => today();

  void select(DateTime date) =>
      state = clampToCalendar(DateUtils.dateOnly(date));
}

final selectedDateProvider = NotifierProvider<SelectedDateNotifier, DateTime>(
  SelectedDateNotifier.new,
);

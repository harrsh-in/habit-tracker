import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

class SelectedDateNotifier extends Notifier<DateTime> {
  // Today to start with. A selection on today moves on with it at midnight; any other date stays.
  @override
  DateTime build() {
    ref.listen(todayProvider, (previousToday, now) {
      if (state == previousToday) state = now;
    });
    return ref.read(todayProvider);
  }

  void select(DateTime date) =>
      state = clampToCalendar(DateUtils.dateOnly(date));
}

final selectedDateProvider = NotifierProvider<SelectedDateNotifier, DateTime>(
  SelectedDateNotifier.new,
);

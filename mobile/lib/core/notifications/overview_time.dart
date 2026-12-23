import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/usage_data/collection.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:shared_preferences/shared_preferences.dart';

const defaultOverviewTime = TimeOfDay(hour: 9, minute: 0);
const _key = 'overview_time';
// Stored when the user turns it off, as nothing stored means the default.
const _off = 'off';

// When the daily overview comes, or null when it is off.
Future<TimeOfDay?> readOverviewTime() async =>
    switch (await SharedPreferencesAsync().getString(_key)) {
      null => defaultOverviewTime,
      _off => null,
      final time => timeFromDb(time),
    };

class OverviewTimeNotifier extends AsyncNotifier<TimeOfDay?> {
  @override
  Future<TimeOfDay?> build() => readOverviewTime();

  Future<void> choose(TimeOfDay? time) async {
    final saved = time == null ? _off : timeToDb(time);
    await SharedPreferencesAsync().setString(_key, saved);
    state = AsyncData(time);
    logEvent('overview_changed', {'time': saved});
  }
}

final overviewTimeProvider =
    AsyncNotifierProvider<OverviewTimeNotifier, TimeOfDay?>(
      OverviewTimeNotifier.new,
    );

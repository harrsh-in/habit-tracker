import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:shared_preferences/shared_preferences.dart';

const snoozeOptions = [5, 10, 15, 30];
const defaultSnoozeMinutes = 10;
const _key = 'snooze_minutes';

String snoozeLength(int minutes) => '$minutes minutes';

Future<int> readSnoozeMinutes() async =>
    await SharedPreferencesAsync().getInt(_key) ?? defaultSnoozeMinutes;

class SnoozeMinutesNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() => readSnoozeMinutes();

  Future<void> choose(int minutes) async {
    await SharedPreferencesAsync().setInt(_key, minutes);
    state = AsyncData(minutes);
    logEvent(UsageEvent.snoozeChanged, {'minutes': minutes});
  }
}

final snoozeMinutesProvider = AsyncNotifierProvider<SnoozeMinutesNotifier, int>(
  SnoozeMinutesNotifier.new,
);

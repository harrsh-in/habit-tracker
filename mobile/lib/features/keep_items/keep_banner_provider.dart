import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/pro/keep_choice.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'keep_banner_closed';

// The mark of the banner that was closed last.
class ClosedBannerNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() => SharedPreferencesAsync().getString(_key);

  Future<void> close(String mark) async {
    await SharedPreferencesAsync().setString(_key, mark);
    state = AsyncData(mark);
  }
}

final closedBannerProvider =
    AsyncNotifierProvider<ClosedBannerNotifier, String?>(
      ClosedBannerNotifier.new,
    );

// The last day of Pro that the banner tells of, and the mark that closing it saves. Null while no banner shows.
final keepBannerProvider =
    Provider.autoDispose<({DateTime until, String mark})?>((providerRef) {
      final until = providerRef.watch(keepUntilProvider);
      final today = providerRef.watch(todayProvider);
      final closed = providerRef.watch(closedBannerProvider);
      final choice = providerRef.watch(keepChoiceProvider).value;
      if (until == null || choice == null || closed.isLoading) return null;
      final daysLeft = dayIndex(until) - dayIndex(today) + 1;
      // A new end date, or the next of the banner days, brings a closed banner back.
      for (final days in keepBannerDays) {
        if (daysLeft <= days) {
          final mark = '${isoDate(until)} $days';
          return mark == closed.value ? null : (until: until, mark: mark);
        }
      }
      return null;
    });

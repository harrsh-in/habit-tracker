import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/period.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/habit/habit_log_view.dart';
import 'package:nudge/features/habit/stats_cards.dart';

// One month or year of the item. The bar on top drives every card below it, except All time, and scrolls away with them to leave room on small screens (user choice). A swipe over the cards does the same as its arrows.
class StatsTab extends ConsumerStatefulWidget {
  const StatsTab(this.item, {this.month, super.key});

  final ActionItem item;
  // The month to open on. Null is the last one that counts.
  final DateTime? month;

  @override
  ConsumerState<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends ConsumerState<StatsTab> {
  var _period = Period.month;

  // A day of the shown month or year. Null follows the last day that counts.
  late DateTime? _day = widget.month;

  void _showDay(DateTime day) => setState(() => _day = day);

  void _showPeriod(Period period) {
    logEvent(UsageEvent.statsPeriodChanged, {'period': period.name});
    setState(() => _period = period);
  }

  @override
  Widget build(BuildContext context) {
    // Only the Month view is free.
    final isLocked = _period == Period.year && !ref.watch(isProProvider);
    return HabitLogView(
      item: widget.item,
      builder: (log) => StatsCards(
        log: log,
        period: _period,
        day: _day,
        isLocked: isLocked,
        onPeriod: _showPeriod,
        onDay: _showDay,
      ),
    );
  }
}

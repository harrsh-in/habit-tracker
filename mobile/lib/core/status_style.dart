import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:material_ui/material_ui.dart';

// The short names shown next to a status color: the entry sheet and the counts of the statistics ring.
const statusNames = {
  ItemStatus.pending: 'Pending',
  ItemStatus.done: 'Done',
  ItemStatus.failed: 'Fail',
  ItemStatus.skipped: 'Skipped',
};

// The names on the buttons that set a status: an action, so "Skip" and not "Skipped".
final statusActions = {...statusNames, ItemStatus.skipped: 'Skip'};

// A running streak is green. Null (the normal text color) when there is none.
Color? streakColor(AppColors colors, int current) =>
    current > 0 ? colors.done : null;

// The habit score, from green down to red (user choice).
Color scoreColor(AppColors colors, int percent) => switch (percent) {
  < 25 => colors.failed,
  < 50 => colors.orange,
  < 75 => colors.yellow,
  _ => colors.done,
};

typedef StatusStyle = ({IconData icon, Color color, Color? fill});

// How a status looks wherever it is drawn: icon, color and the soft fill behind it. Pending is amber here. The Today list keeps its grey clock instead (see `StatusDisc`).
StatusStyle statusStyle(AppColors colors, ItemStatus status) =>
    switch (status) {
      ItemStatus.pending => (
        icon: Icons.schedule,
        color: colors.pending,
        fill: colors.pendingSoft,
      ),
      ItemStatus.upcoming => (
        icon: Icons.schedule,
        color: colors.faint,
        fill: null,
      ),
      // Amber like pending, as it is still open. The dots tell them apart.
      ItemStatus.inProgress => (
        icon: Icons.more_horiz,
        color: colors.pending,
        fill: colors.pendingSoft,
      ),
      ItemStatus.done => (
        icon: Icons.check,
        color: colors.done,
        fill: colors.doneSoft,
      ),
      ItemStatus.failed => (
        icon: Icons.close,
        color: colors.failed,
        fill: colors.failedSoft,
      ),
      ItemStatus.skipped => (
        icon: Icons.remove,
        color: colors.skipped,
        fill: colors.skippedSoft,
      ),
    };

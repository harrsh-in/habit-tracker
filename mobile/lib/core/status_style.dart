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

// A running streak is green. Null (the normal text color) when there is none.
Color? streakColor(AppColors colors, int current) =>
    current > 0 ? colors.done : null;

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

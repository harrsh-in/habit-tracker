import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/item_status.dart';
import 'package:material_ui/material_ui.dart';

// The short names shown next to a status color: the entry sheet and the legend
// of the statistics chart.
const statusNames = {
  ItemStatus.pending: 'Pending',
  ItemStatus.done: 'Done',
  ItemStatus.failed: 'Fail',
  ItemStatus.skipped: 'Skipped',
};

typedef StatusStyle = ({IconData icon, Color color, Color? fill});

// How a status looks wherever it is drawn: icon, color and the soft fill behind
// it. Pending is amber here. The Today list keeps its grey clock instead (see
// `StatusDisc`).
StatusStyle statusStyle(AppColors c, ItemStatus status) => switch (status) {
  ItemStatus.pending => (
    icon: Icons.schedule,
    color: c.pending,
    fill: c.pendingSoft,
  ),
  ItemStatus.upcoming => (icon: Icons.schedule, color: c.faint, fill: null),
  ItemStatus.done => (icon: Icons.check, color: c.done, fill: c.doneSoft),
  ItemStatus.failed => (icon: Icons.close, color: c.failed, fill: c.failedSoft),
  ItemStatus.skipped => (
    icon: Icons.remove,
    color: c.skipped,
    fill: c.skippedSoft,
  ),
};

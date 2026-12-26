import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/item_status.dart';

// The short names shown next to a status color: the entry sheet and the counts of the statistics ring.
const statusNames = {
  ItemStatus.pending: 'Pending',
  ItemStatus.done: 'Done',
  ItemStatus.failed: 'Fail',
  ItemStatus.skipped: 'Skipped',
};

String statusName(ItemStatus status) => statusNames[status] ?? status.label;

// The name on the button that sets a status: an action, so "Skip" and not "Skipped".
String statusAction(ItemStatus status) =>
    status == ItemStatus.skipped ? 'Skip' : statusName(status);

// A running streak is green. Null (the normal text color) when there is none.
Color? streakColor(AppColors colors, int current) =>
    current > 0 ? colors.done : null;

// The habit score, from green down to red (user choice).
Color scoreColor(AppColors colors, int percent) => switch (percent) {
  < 25 => colors.failed,
  < 50 => colors.orange,
  < 75 => colors.pending,
  _ => colors.done,
};

typedef StatusStyle = ({IconData icon, Color color, Color solid, Color? fill});

// The status disc of a row on Today. It is like [statusStyle], but a pending item keeps a grey clock there (user choice).
({IconData icon, Color color, Color? fill}) discStyle(
  AppColors colors,
  ItemStatus status,
) {
  final style = statusStyle(colors, status);
  return status == ItemStatus.pending
      ? (icon: style.icon, color: colors.muted, fill: colors.subtle)
      : (icon: style.icon, color: style.color, fill: style.fill);
}

// How a status looks wherever it is drawn: icon, color for text and icons, solid for shapes, and the soft fill behind them. Pending is amber here. The Today list keeps its grey clock instead (see [discStyle]).
StatusStyle statusStyle(AppColors colors, ItemStatus status) =>
    switch (status) {
      ItemStatus.pending => (
        icon: Icons.schedule,
        color: colors.pending,
        solid: colors.pendingSolid,
        fill: colors.pendingSoft,
      ),
      ItemStatus.upcoming => (
        icon: Icons.schedule,
        color: colors.faint,
        solid: colors.faint,
        fill: null,
      ),
      ItemStatus.done => (
        icon: Icons.check,
        color: colors.done,
        solid: colors.doneSolid,
        fill: colors.doneSoft,
      ),
      ItemStatus.failed => (
        icon: Icons.close,
        color: colors.failed,
        solid: colors.failedSolid,
        fill: colors.failedSoft,
      ),
      ItemStatus.skipped => (
        icon: Icons.remove,
        color: colors.skipped,
        solid: colors.skippedSolid,
        fill: colors.skippedSoft,
      ),
    };

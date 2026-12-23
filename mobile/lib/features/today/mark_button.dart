import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/edit_amount.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/widgets/tappable.dart';
import 'package:nudge/features/today/status_disc.dart';

// The status disc at the end of a row. A tap marks the item done, and a done one pending again; a numeric item asks for its number (user choice). A day ahead cannot be marked, so there the tap goes to the row.
class MarkButton extends ConsumerWidget {
  const MarkButton({
    required this.item,
    required this.day,
    required this.status,
    required this.entry,
    super.key,
  });

  final ActionItem item;
  final DateTime day;
  final ItemStatus status;
  final Entry? entry;

  Future<void> _mark(BuildContext context, WidgetRef widgetRef) {
    if (entry?.target ?? item.target case final target?) {
      return editAmount(
        context,
        widgetRef,
        item: item,
        day: day,
        entry: entry,
        target: target,
      );
    }
    final database = widgetRef.read(databaseProvider);
    return saveOrTell(
      ScaffoldMessenger.of(context),
      () => saveEntry(
        database,
        item.actionId,
        day,
        status: status == ItemStatus.done
            ? ItemStatus.pending
            : ItemStatus.done,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final isFuture = day.isAfter(widgetRef.watch(todayProvider));
    return Semantics(
      button: true,
      enabled: !isFuture,
      child: Tappable(
        onTap: isFuture ? null : () => _mark(context, widgetRef),
        // The space around the disc takes taps too.
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            space8,
            space12,
            sidePadding,
            space12,
          ),
          child: StatusDisc(status),
        ),
      ),
    );
  }
}

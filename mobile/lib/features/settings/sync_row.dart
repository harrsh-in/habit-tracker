import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account_provider.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/sync/sync_provider.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/field_hint.dart';
import 'package:nudge/core/widgets/field_row.dart';

// Whether the account has everything on this phone, and why not. A tap syncs now.
class SyncRow extends ConsumerWidget {
  const SyncRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final (:syncedToken, :problem) = widgetRef.watch(syncProvider);
    final token = widgetRef.watch(accountProvider).value?.token;
    final hasFailed = problem != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldRow(
          label: 'Sync',
          icon: Icons.sync,
          inset: 0,
          value: hasFailed
              ? 'Not synced'
              : syncedToken == token
              ? 'Up to date'
              : syncingLabel,
          valueColor: hasFailed ? context.colors.failed : null,
          onTap: () {
            logEvent(UsageEvent.syncRequested);
            widgetRef.read(syncProvider.notifier).sync();
          },
        ),
        FieldHint(problem),
      ],
    );
  }
}

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/pro/keep_choice.dart';
import 'package:nudge/core/pro/pro_provider.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/widgets/field_hint.dart';
import 'package:nudge/core/widgets/field_row.dart';
import 'package:nudge/features/settings/page_row.dart';
import 'package:nudge/features/settings/pro_status.dart';

// The plan, with the way to the paywall, where it is changed or canceled. Under it the choice of the items to keep, while there is one.
class ProSettings extends ConsumerWidget {
  const ProSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    // The plan ends at midnight.
    widgetRef.watch(todayProvider);
    final saved = widgetRef.watch(entitlementProvider);
    // An empty row, so a Pro user never sees "Free" first.
    if (saved.isLoading) return const SizedBox(height: rowHeight);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldRow(
          label: 'Nudge Pro',
          icon: Icons.workspace_premium_outlined,
          value: proStatus(saved.value, clock.now()),
          inset: 0,
          onTap: () => context.pushNamed(AppRoute.paywall.name),
        ),
        // A lifetime purchase does not end a subscription.
        FieldHint(
          (saved.value?.isChargedTwice ?? false) &&
                  widgetRef.watch(isProProvider)
              ? 'Your subscription still renews. Cancel it in Google Play.'
              : null,
        ),
        if (widgetRef.watch(keepChoiceProvider).value != null)
          const PageRow(
            label: 'Keep $freeItemLimit items',
            icon: Icons.checklist,
            route: AppRoute.keepItems,
          ),
      ],
    );
  }
}

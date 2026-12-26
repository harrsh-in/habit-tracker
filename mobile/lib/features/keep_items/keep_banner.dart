import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/dates.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/today_provider.dart';
import 'package:nudge/core/widgets/haptic_icon_button.dart';
import 'package:nudge/core/widgets/hint_text.dart';
import 'package:nudge/core/widgets/reveal.dart';
import 'package:nudge/core/widgets/tappable.dart';
import 'package:nudge/features/keep_items/keep_banner_provider.dart';

// Asks which items to keep, in the days before Pro ends.
class KeepBanner extends ConsumerWidget {
  const KeepBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final banner = widgetRef.watch(keepBannerProvider);
    final today = widgetRef.watch(todayProvider);
    return Reveal(
      child: banner == null
          ? null
          : Padding(
              padding: const EdgeInsets.fromLTRB(space8, space8, space8, 0),
              child: Tappable(
                onTap: () => context.pushNamed(AppRoute.keepItems.name),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: corners,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      space16,
                      space4,
                      space4,
                      space4,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nudge Pro ends ${banner.until == today ? 'today' : fullDate(banner.until)}',
                                style: rowStyle,
                              ),
                              const HintText(
                                'Choose the $freeItemLimit items to keep',
                              ),
                            ],
                          ),
                        ),
                        HapticIconButton(
                          tooltip: 'Close',
                          icon: Icons.close,
                          size: smallIconSize,
                          onPressed: () => saveOrTell(
                            ScaffoldMessenger.of(context),
                            () => widgetRef
                                .read(closedBannerProvider.notifier)
                                .close(banner.mark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

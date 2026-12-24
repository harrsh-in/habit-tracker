import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/internet.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/hairline.dart';
import 'package:nudge/core/widgets/reveal.dart';

// The foot of a screen: [child], and under it a line for as long as there is no internet.
class OfflineFooter extends ConsumerWidget {
  const OfflineFooter({this.child, super.key});

  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    // Nothing is said until Android answers.
    final isOnline = widgetRef.watch(isOnlineProvider).value ?? true;
    final color = context.colors.muted;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?child,
          Reveal(
            child: isOnline
                ? null
                : Semantics(
                    liveRegion: true,
                    child: Column(
                      children: [
                        const Hairline(),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: sidePadding,
                            vertical: space8,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: space8,
                            children: [
                              Icon(
                                Icons.cloud_off_outlined,
                                size: smallIconSize,
                                color: color,
                              ),
                              Flexible(
                                child: Text(
                                  'No internet. Some features may not work.',
                                  style: hintStyle.copyWith(color: color),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

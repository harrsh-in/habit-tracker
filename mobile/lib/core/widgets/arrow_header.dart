import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/haptic_icon_button.dart';
import 'package:nudge/core/widgets/header_text.dart';
import 'package:nudge/core/widgets/swipe_steps.dart';

// A title over an optional muted subtitle, with an arrow on each side. A swipe over the title does the same as the arrows. A null [onPrevious] or [onNext] disables that arrow. The title and the subtitle are separate buttons ([onTitleTap], [onSubtitleTap]), plain text when null.
class ArrowHeader extends StatelessWidget {
  const ArrowHeader({
    super.key,
    required this.title,
    this.subtitle,
    required this.arrowUnit,
    this.onTitleTap,
    this.onSubtitleTap,
    this.onPrevious,
    this.onNext,
  });

  final String title;
  final String? subtitle;
  // What one arrow tap moves, for its tooltip and screen reader name: "Previous month".
  final String arrowUnit;
  final VoidCallback? onTitleTap;
  final VoidCallback? onSubtitleTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      HapticIconButton(
        tooltip: 'Previous $arrowUnit',
        icon: Icons.chevron_left,
        onPressed: onPrevious,
      ),
      Expanded(
        child: SwipeSteps(
          onPrevious: onPrevious,
          onNext: onNext,
          child: Column(
            children: [
              HeaderText(
                title,
                style: headingStyle,
                onTap: onTitleTap,
                // A title on its own gets a taller tap area.
                padding: subtitle == null ? space14 : space4,
              ),
              if (subtitle case final subtitleText?)
                HeaderText(
                  subtitleText,
                  style: labelStyle.copyWith(color: context.colors.muted),
                  onTap: onSubtitleTap,
                  padding: space4,
                ),
            ],
          ),
        ),
      ),
      HapticIconButton(
        tooltip: 'Next $arrowUnit',
        icon: Icons.chevron_right,
        onPressed: onNext,
      ),
    ],
  );
}

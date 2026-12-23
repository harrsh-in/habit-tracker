import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/swipe_steps.dart';
import 'package:nudge/core/widgets/tappable.dart';

// A title over an optional muted subtitle, with an arrow on each side. A swipe over the title does the same as the arrows. A null [onPrevious] or [onNext] disables that arrow. The title and the subtitle are separate buttons ([onTitleTap], [onSubtitleTap]), plain text when null.
class ArrowHeader extends StatelessWidget {
  const ArrowHeader({
    super.key,
    required this.title,
    this.subtitle,
    required this.previousLabel,
    required this.nextLabel,
    this.onTitleTap,
    this.onSubtitleTap,
    this.onPrevious,
    this.onNext,
  });

  final String title;
  final String? subtitle;
  // Tooltip and screen reader name of each arrow.
  final String previousLabel;
  final String nextLabel;
  final VoidCallback? onTitleTap;
  final VoidCallback? onSubtitleTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  Widget _text(String text, TextStyle style, VoidCallback? onTap) => Tappable(
    onTap: onTap,
    child: Padding(
      // A title on its own gets a taller tap area.
      padding: EdgeInsets.symmetric(
        horizontal: space16,
        vertical: subtitle == null ? space14 : space4,
      ),
      child: FadeOnChange(
        value: text,
        child: Text(text, style: style),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: previousLabel,
        icon: const Icon(Icons.chevron_left),
        onPressed: withHaptic(onPrevious),
      ),
      Expanded(
        child: SwipeSteps(
          onPrevious: onPrevious,
          onNext: onNext,
          child: Column(
            children: [
              _text(title, headingStyle, onTitleTap),
              if (subtitle case final subtitleText?)
                _text(
                  subtitleText,
                  labelStyle.copyWith(color: context.colors.muted),
                  onSubtitleTap,
                ),
            ],
          ),
        ),
      ),
      IconButton(
        tooltip: nextLabel,
        icon: const Icon(Icons.chevron_right),
        onPressed: withHaptic(onNext),
      ),
    ],
  );
}

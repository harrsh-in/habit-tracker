import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/features/account/password_level.dart';

// The strength as five parts, with its name under them.
class PasswordBar extends StatelessWidget {
  const PasswordBar(this.level, {super.key});

  final PasswordLevel level;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (level) {
      PasswordLevel.empty || PasswordLevel.weak => colors.failedSolid,
      PasswordLevel.fair => colors.orange,
      PasswordLevel.medium => colors.pendingSolid,
      PasswordLevel.strong || PasswordLevel.veryStrong => colors.doneSolid,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: space8,
      children: [
        Row(
          spacing: space6,
          children: [
            for (var part = 1; part < PasswordLevel.values.length; part++)
              Expanded(
                child: AnimatedContainer(
                  duration: fadeDuration,
                  height: space6,
                  decoration: BoxDecoration(
                    color: part <= level.index ? color : colors.subtle,
                    borderRadius: BorderRadius.circular(tinyRadius),
                  ),
                ),
              ),
          ],
        ),
        Semantics(
          liveRegion: true,
          child: Text('Level: ${level.label}', style: hintStyle),
        ),
      ],
    );
  }
}

import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/features/habit/section_band.dart';
import 'package:material_ui/material_ui.dart';

// A [SectionBand] with a thin icon on the left and the [title] in a small tag in the middle, then the [child].
class SectionPanel extends StatelessWidget {
  const SectionPanel({
    required this.icon,
    required this.title,
    required this.child,
    super.key,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => SectionBand(
    child: Column(
      spacing: space16,
      children: [
        Row(
          children: [
            Icon(icon, size: rowIconSize),
            Expanded(
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.cell,
                    borderRadius: BorderRadius.circular(smallRadius),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: space12,
                      vertical: space4,
                    ),
                    child: Text(title, style: labelStyle),
                  ),
                ),
              ),
            ),
            // Balances the icon, so the tag stays in the middle.
            const SizedBox(width: rowIconSize),
          ],
        ),
        child,
      ],
    ),
  );
}

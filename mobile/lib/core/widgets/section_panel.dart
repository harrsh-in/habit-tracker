import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// A full-width band on the surface color with a gap above it. A thin icon sits
// on the left and the [title] in a small tag in the middle, then the [child].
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
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: ColoredBox(
        color: c.surface,
        child: Padding(
          padding: const EdgeInsets.all(sidePadding),
          child: Column(
            spacing: 16,
            children: [
              Row(
                children: [
                  Icon(icon, size: rowIconSize),
                  Expanded(
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.cell,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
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
        ),
      ),
    );
  }
}

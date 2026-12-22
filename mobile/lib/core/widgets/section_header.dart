import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// Uppercase section title that screen readers list as a heading.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: space8),
    // container: its own node, so it is not merged into the content around it.
    child: Semantics(
      header: true,
      container: true,
      child: Text(
        text,
        style: spacedLabelStyle.copyWith(color: context.colors.muted),
      ),
    ),
  );
}

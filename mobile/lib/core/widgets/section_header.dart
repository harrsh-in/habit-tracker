import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';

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

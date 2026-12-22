import 'package:habit_tracker/core/app_colors.dart';
import 'package:material_ui/material_ui.dart';

// Uppercase section title that screen readers list as a heading.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    // container: its own node, so it is not merged into the content around it.
    child: Semantics(
      header: true,
      container: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          letterSpacing: 0.8,
          color: context.colors.muted,
        ),
      ),
    ),
  );
}

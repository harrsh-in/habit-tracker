import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:material_ui/material_ui.dart';

// A full-width band on the surface color with a gap above it, for one block of a detail screen.
class SectionBand extends StatelessWidget {
  const SectionBand({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: space8),
    child: ColoredBox(
      color: context.colors.surface,
      child: Padding(padding: const EdgeInsets.all(sidePadding), child: child),
    ),
  );
}

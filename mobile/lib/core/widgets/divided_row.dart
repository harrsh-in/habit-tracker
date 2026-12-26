import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/widgets/hairline.dart';

// Cells of equal width side by side, with a hairline between them.
class DividedRow extends StatelessWidget {
  const DividedRow(this.cells, {super.key});

  final List<Widget> cells;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      children: [
        for (final (index, cell) in cells.indexed) ...[
          if (index > 0) const Hairline(vertical: true),
          Expanded(child: cell),
        ],
      ],
    ),
  );
}

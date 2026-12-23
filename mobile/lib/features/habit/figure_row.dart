import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:material_ui/material_ui.dart';

// One number of a statistics card: a hairline, its name and its value.
class FigureRow extends StatelessWidget {
  const FigureRow(this.label, this.value, {this.color, super.key});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Hairline(),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: space14),
        child: SizedBox(
          width: double.infinity,
          // A long value goes under its name.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: rowGap,
            children: [
              Text(label, style: rowStyle),
              Text(value, style: rowStyle.copyWith(color: color)),
            ],
          ),
        ),
      ),
    ],
  );
}

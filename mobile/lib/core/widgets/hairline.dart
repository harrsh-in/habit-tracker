import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';

// The thin line between rows. Use [hairlineSide] where a border is needed.
class Hairline extends StatelessWidget {
  const Hairline({super.key, this.indent = 0, this.vertical = false});

  final double indent;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.hairline;
    return vertical
        ? VerticalDivider(
            width: hairlineWidth,
            thickness: hairlineWidth,
            color: color,
          )
        : Divider(
            height: hairlineWidth,
            thickness: hairlineWidth,
            indent: indent,
            color: color,
          );
  }
}

BorderSide hairlineSide(AppColors colors) =>
    BorderSide(color: colors.hairline, width: hairlineWidth);

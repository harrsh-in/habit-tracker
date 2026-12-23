import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';

const _thumbRadius = 10.0;

// A slider over a bar that shows the colors it goes through ([track]).
class ColorSlider extends StatelessWidget {
  const ColorSlider({
    required this.label,
    required this.value,
    required this.track,
    required this.onChanged,
    this.max = 1,
    super.key,
  });

  final String label;
  final double value;
  final double max;
  final List<Color> track;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: hintStyle.copyWith(color: colors.muted)),
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: space12,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: track),
                  borderRadius: BorderRadius.circular(space6),
                ),
              ),
              SliderTheme(
                data: SliderThemeData(
                  trackHeight: space12,
                  activeTrackColor: Colors.transparent,
                  inactiveTrackColor: Colors.transparent,
                  thumbColor: colors.text,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: _thumbRadius,
                    elevation: 0,
                    pressedElevation: 0,
                  ),
                  overlayShape: SliderComponentShape.noOverlay,
                ),
                child: SizedBox(
                  height: tapTargetSize,
                  child: Slider(
                    value: value,
                    max: max,
                    onChanged: onChanged,
                    onChangeStart: (_) => haptic(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

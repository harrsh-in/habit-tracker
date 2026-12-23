import 'package:flutter/services.dart';
import 'package:habit_tracker/core/category_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:habit_tracker/core/widgets/field_hint.dart';
import 'package:habit_tracker/features/categories/color_dot.dart';
import 'package:habit_tracker/features/categories/color_slider.dart';
import 'package:material_ui/material_ui.dart';

const _hexLength = 6;

// Any color, by sliders or as a hex number. Returns null when cancelled.
Future<Color?> showCustomColorDialog(
  BuildContext context, {
  required Color initial,
}) => showDialog<Color>(
  context: context,
  builder: (_) => _CustomColorDialog(initial),
);

class _CustomColorDialog extends StatefulWidget {
  const _CustomColorDialog(this.initial);

  final Color initial;

  @override
  State<_CustomColorDialog> createState() => _CustomColorDialogState();
}

class _CustomColorDialogState extends State<_CustomColorDialog> {
  // Kept as hue, saturation and brightness, as a grey or black color alone would lose its hue.
  late var _hsv = HSVColor.fromColor(widget.initial);
  late final _hex = TextEditingController(text: colorHex(widget.initial));

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _slide(HSVColor hsv) => setState(() {
    _hsv = hsv;
    _hex.text = colorHex(hsv.toColor());
  });

  void _type(String text) => setState(() {
    if (text.length == _hexLength) {
      _hsv = HSVColor.fromColor(Color(0xFF000000 | int.parse(text, radix: 16)));
    }
  });

  @override
  Widget build(BuildContext context) {
    final color = _hsv.toColor();
    final isValid = _hex.text.length == _hexLength;
    return DialogFrame(
      title: 'Custom color',
      onConfirm: isValid ? () => Navigator.pop(context, color) : null,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(sidePadding),
            child: Column(
              spacing: space8,
              children: [
                Row(
                  spacing: space12,
                  children: [
                    ColorDot(color, size: smallTileSize),
                    Expanded(
                      child: TextField(
                        controller: _hex,
                        style: titleStyle,
                        textCapitalization: TextCapitalization.characters,
                        autocorrect: false,
                        // A pasted "#D2382D" loses its "#".
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp('[0-9a-fA-F]'),
                          ),
                          LengthLimitingTextInputFormatter(_hexLength),
                        ],
                        decoration: const InputDecoration(prefixText: '# '),
                        onChanged: _type,
                      ),
                    ),
                  ],
                ),
                ColorSlider(
                  label: 'Hue',
                  value: _hsv.hue,
                  max: 360,
                  track: [
                    for (var hue = 0.0; hue <= 360; hue += 60)
                      HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
                  ],
                  onChanged: (hue) => _slide(_hsv.withHue(hue)),
                ),
                ColorSlider(
                  label: 'Saturation',
                  value: _hsv.saturation,
                  track: [
                    _hsv.withSaturation(0).toColor(),
                    _hsv.withSaturation(1).toColor(),
                  ],
                  onChanged: (saturation) =>
                      _slide(_hsv.withSaturation(saturation)),
                ),
                ColorSlider(
                  label: 'Brightness',
                  value: _hsv.value,
                  track: [
                    _hsv.withValue(0).toColor(),
                    _hsv.withValue(1).toColor(),
                  ],
                  onChanged: (brightness) => _slide(_hsv.withValue(brightness)),
                ),
              ],
            ),
          ),
          FieldHint(
            isValid ? null : 'Enter 6 characters, 0 to 9 and A to F.',
            indent: sidePadding,
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

// The fixed shades a category can have (user choice, from the user's screenshot). They are data saved with the category, so they are the same in both themes.
const categoryPalette = [
  Color(0xFFD2382D),
  Color(0xFFE44456),
  Color(0xFFD22D61),
  Color(0xFFCC33A6),
  Color(0xFFBF33CC),
  Color(0xFF9B63E9),
  Color(0xFF8274E7),
  Color(0xFF4A6ED9),
  Color(0xFF3386C1),
  Color(0xFF3F9EA6),
  Color(0xFF36A17D),
  Color(0xFF45A160),
  Color(0xFF449933),
  Color(0xFF73AD38),
  Color(0xFF8FAC39),
  Color(0xFFAD961F),
  Color(0xFFEC9513),
  Color(0xFFEC8013),
  Color(0xFFCC6633),
  Color(0xFFCC4D33),
];

// What is drawn on top of [color]: white on a dark or medium color, a dark shade of it on a light one. White has a contrast of 3:1, the least for an icon, up to a luminance of 0.3.
Color onCategoryColor(Color color) => color.computeLuminance() > 0.3
    ? Color.alphaBlend(Colors.black.withValues(alpha: 0.8), color)
    : Colors.white;

// "D2382D".
String colorHex(Color color) => (color.toARGB32() & 0xFFFFFF)
    .toRadixString(16)
    .padLeft(6, '0')
    .toUpperCase();

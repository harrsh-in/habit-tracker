import 'package:habit_tracker/core/layout.dart';

// Item row sizes that depend on each other: the divider starts under the title,
// so its inset is the side padding plus the tile and the gap.
const rowTileSize = 40.0;
const rowDividerInset = sidePadding + rowTileSize + rowGap;

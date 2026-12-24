import 'package:material_ui/material_ui.dart' show BorderRadius, Curves, Radius;

// Sizes and timings used in more than one place (docs/visual-design.md section 4). Change a value here, not at each use.
const sidePadding = 16.0;
const rowHeight = 52.0;
const rowGap = 16.0;
const rowIconSize = 22.0;
// Where the text of a row starts, past its icon: chips and hints line up here.
const rowTextInset = 52.0;
const hairlineWidth = 0.5;
// Touch targets are at least this big (docs/visual-design.md section 4).
const tapTargetSize = 48.0;
// The fields and the code tiles of the account pages.
const accountFieldHeight = 60.0;
// The button of the account pages. As high as the widget of Turnstile, which it takes the place of.
const submitHeight = 65.0;
const dotSize = 10.0;
// A category tile in a list or an app bar.
const smallTileSize = 32.0;

// Spacing scale for gaps and padding.
const space2 = 2.0;
const space4 = 4.0;
const space6 = 6.0;
const space8 = 8.0;
const space12 = 12.0;
const space14 = 14.0;
const space16 = 16.0;
const space20 = 20.0;
const space24 = 24.0;

const tinyIconSize = 14.0;
const smallIconSize = 18.0;
const mediumIconSize = 20.0;
const largeIconSize = 24.0;

// Corner of small shapes: the title tag of a detail panel, the AM and PM buttons of the time picker.
const smallRadius = 8.0;
const tinyRadius = 4.0;
const mediumRadius = 12.0;
// Corner of pills and chips: the days of the date strip, the picked days of a repeat rule.
const pillRadius = 16.0;
// Corner of large surfaces: bottom sheets, dialogs, the cards of the Plans screen.
const largeRadius = 20.0;

// The bars of the statistics charts.
const barWidth = 14.0;
const barRadius = BorderRadius.vertical(top: Radius.circular(tinyRadius));

// Motion (docs/visual-design.md section 8): [fadeDuration] for a color or icon that changes in place, [slideDuration] for anything that moves, grows or is replaced.
const fadeDuration = Duration(milliseconds: 150);
const slideDuration = Duration(milliseconds: 250);
const motionCurve = Curves.easeOutCubic;

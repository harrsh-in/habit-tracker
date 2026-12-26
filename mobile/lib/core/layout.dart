import 'package:material_ui/material_ui.dart' show BorderRadius, Curves, Radius;

// Sizes and timings used in more than one place (docs/visual-design.md section 4). Change a value here, not at each use.
const sidePadding = 16.0;
const rowHeight = 52.0;
const rowGap = 16.0;
const rowIconSize = 22.0;
// Where the text of a row starts, past its icon: chips and hints line up here.
const rowTextInset = 52.0;
const hairlineWidth = 0.5;
// The outline of a field, and of the one that takes the typing.
const outlineWidth = 1.0;
const activeOutlineWidth = 2.0;
// Touch targets are at least this big (docs/visual-design.md section 4).
const tapTargetSize = 48.0;
// The fields and the code tiles of the account pages.
const accountFieldHeight = 60.0;
const dotSize = 10.0;
// A category tile in a list or an app bar.
const smallTileSize = 32.0;

// The space at the end of a list, so the add button never covers its last row.
const addButtonRoom = tapTargetSize + 2 * space16;

// Spacing scale for gaps and padding.
const space2 = 2.0;
const space4 = 4.0;
const space6 = 6.0;
const space8 = 8.0;
const space10 = 10.0;
const space12 = 12.0;
const space14 = 14.0;
const space16 = 16.0;
const space20 = 20.0;
const space24 = 24.0;

const tinyIconSize = 14.0;
const smallIconSize = 18.0;
const mediumIconSize = 20.0;
const largeIconSize = 24.0;

// The only corner of the app (user choice). Flutter makes it smaller on a shape that is too small for it.
const _corner = Radius.circular(16);
const corners = BorderRadius.all(_corner);
// For what stands on an edge: bottom sheets, the bars of the charts.
const topCorners = BorderRadius.vertical(top: _corner);

// The bars of the statistics charts.
const barWidth = 14.0;

// The animation of a download: the cloud, the way down to the phone, the phone, one dash with its gap, and the time a dash takes to move by that.
const downloadCloudWidth = 112.0;
const downloadCloudHeight = 72.0;
const downloadFlowSize = 72.0;
const downloadPhoneWidth = 60.0;
const downloadPhoneHeight = 108.0;
const dashStep = 16.0;
const dashDuration = Duration(milliseconds: 800);

// Motion (docs/visual-design.md section 8): [fadeDuration] for a color or icon that changes in place, [slideDuration] for anything that moves, grows or is replaced.
const fadeDuration = Duration(milliseconds: 150);
const slideDuration = Duration(milliseconds: 250);
const motionCurve = Curves.easeOutCubic;

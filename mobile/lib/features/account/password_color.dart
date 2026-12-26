import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/features/account/password_level.dart';

// From red for weak up to green for strong.
Color passwordColor(AppColors colors, PasswordLevel level) => switch (level) {
  PasswordLevel.empty || PasswordLevel.weak => colors.failedSolid,
  PasswordLevel.fair => colors.orange,
  PasswordLevel.medium => colors.pendingSolid,
  PasswordLevel.strong || PasswordLevel.veryStrong => colors.doneSolid,
};

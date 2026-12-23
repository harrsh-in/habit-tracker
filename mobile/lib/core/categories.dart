import 'package:habit_tracker/core/app_colors.dart';
import 'package:material_ui/material_ui.dart';

// The default category stays grey, so a color always means a category was picked.
final _other = (
  icon: Icons.interests_outlined,
  color: (AppColors colors) => colors.muted,
);

final _styles = {
  'Health': (
    icon: Icons.favorite_border,
    color: (AppColors colors) => colors.pink,
  ),
  'Fitness': (
    icon: Icons.fitness_center,
    color: (AppColors colors) => colors.orange,
  ),
  'Finance': (
    icon: Icons.account_balance_wallet_outlined,
    color: (AppColors colors) => colors.teal,
  ),
  'Work': (icon: Icons.work_outline, color: (AppColors colors) => colors.sky),
  'Learning': (
    icon: Icons.school_outlined,
    color: (AppColors colors) => colors.fuchsia,
  ),
  'Home': (icon: Icons.home_outlined, color: (AppColors colors) => colors.tan),
  'Personal': (
    icon: Icons.person_outline,
    color: (AppColors colors) => colors.olive,
  ),
  'Other': _other,
};

final categories = _styles.keys.toList();

// How a category looks wherever it is drawn.
({IconData icon, Color color}) categoryStyle(
  AppColors colors,
  String category,
) {
  final (:icon, :color) = _styles[category] ?? _other;
  return (icon: icon, color: color(colors));
}

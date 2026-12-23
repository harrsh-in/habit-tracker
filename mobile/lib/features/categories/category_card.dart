import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

// One cell of the Categories screen. The one that creates a category is [isOutlined], so it does not look like a category.
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    required this.name,
    required this.trailing,
    required this.onTap,
    this.isOutlined = false,
    super.key,
  });

  final String name;
  final Widget trailing;
  // Null for a category that cannot be changed.
  final VoidCallback? onTap;
  final bool isOutlined;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.only(left: space12, right: space8),
            decoration: BoxDecoration(
              color: isOutlined ? null : colors.surface,
              border: isOutlined ? Border.all(color: colors.hairline) : null,
              borderRadius: BorderRadius.circular(mediumRadius),
            ),
            child: Row(
              spacing: space8,
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: rowStyle,
                  ),
                ),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

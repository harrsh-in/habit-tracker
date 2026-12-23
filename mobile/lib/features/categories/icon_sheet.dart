import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/category_icons.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/widgets/section_header.dart';
import 'package:habit_tracker/features/categories/icon_choice.dart';
import 'package:material_ui/material_ui.dart';

// Picks an icon by its group or by search. Returns its name, or null when closed.
Future<String?> showIconSheet(
  BuildContext context, {
  required String selected,
  required Color color,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => FractionallySizedBox(
    heightFactor: 0.9,
    child: _IconSheet(selected: selected, color: color),
  ),
);

class _IconSheet extends StatefulWidget {
  const _IconSheet({required this.selected, required this.color});

  final String selected;
  final Color color;

  @override
  State<_IconSheet> createState() => _IconSheetState();
}

class _IconSheetState extends State<_IconSheet> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // The names of each group that fit the search, without the empty groups.
    final groups = {
      for (final MapEntry(key: group, value: icons)
          in categoryIconGroups.entries)
        group: [
          for (final MapEntry(key: name, value: (_, words)) in icons.entries)
            if ('$group $name $words'.toLowerCase().contains(_query)) name,
        ],
    }..removeWhere((_, names) => names.isEmpty);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              sidePadding,
              0,
              sidePadding,
              space16,
            ),
            child: Row(
              spacing: rowGap,
              children: [
                Icon(Icons.search, size: rowIconSize, color: colors.text),
                Expanded(
                  child: TextField(
                    style: rowStyle,
                    decoration: const InputDecoration(
                      hintText: 'Search icons, for example gym',
                    ),
                    onChanged: (text) =>
                        setState(() => _query = text.trim().toLowerCase()),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: groups.isEmpty
                ? const Center(
                    child: Text(
                      'No icon found. Try another word.',
                      style: rowStyle,
                    ),
                  )
                : CustomScrollView(
                    slivers: [
                      for (final MapEntry(key: group, value: names)
                          in groups.entries) ...[
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: sidePadding,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: SectionHeader(group),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            sidePadding,
                            0,
                            sidePadding,
                            space24,
                          ),
                          sliver: SliverGrid.extent(
                            maxCrossAxisExtent: 64,
                            mainAxisSpacing: space8,
                            crossAxisSpacing: space8,
                            children: [
                              for (final name in names)
                                IconChoice(
                                  name: name,
                                  color: widget.color,
                                  selected: name == widget.selected,
                                  onTap: () => Navigator.pop(context, name),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

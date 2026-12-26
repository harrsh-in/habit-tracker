import 'package:nudge/core/category_icons.dart';

// The names of the icons of each group whose group, name or words hold [query], without the empty groups.
Map<String, List<String>> searchIcons(String query) {
  final typed = query.trim().toLowerCase();
  return {
    for (final MapEntry(key: group, value: icons) in categoryIconGroups.entries)
      group: [
        for (final MapEntry(key: name, value: (_, words)) in icons.entries)
          if ('$group $name $words'.toLowerCase().contains(typed)) name,
      ],
  }..removeWhere((_, names) => names.isEmpty);
}

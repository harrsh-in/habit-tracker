import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// What has a shared widget (CLAUDE.md, "Reuse first"), and the only files that may build it, in order. A new file here needs the user's yes.
const _homes = {
  r'\bFilledButton(\.(icon|tonal|tonalIcon))?\(': [
    'core/widgets/main_button.dart',
    'features/account/submit_button.dart',
  ],
  r'\bTextButton(\.icon)?\(': [
    'core/widgets/bar_button.dart',
    'core/widgets/empty_state.dart',
    'core/widgets/quiet_button.dart',
    'features/account/page_switch.dart',
  ],
  r'\b(Elevated|Outlined)Button(\.icon)?\(': <String>[],
  r'\bIconButton(\.(filled|filledTonal|outlined))?\(': [
    'core/widgets/haptic_icon_button.dart',
  ],
  r'\bFloatingActionButton(\.(small|large|extended))?\(': [
    'core/widgets/add_button.dart',
  ],
  r'\bshowModalBottomSheet\b[<(]': ['core/widgets/show_app_sheet.dart'],
};

void main() {
  test('buttons and sheets are built only by the shared widgets', () {
    final sources = {
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          file.path.substring('lib/'.length): file.readAsStringSync(),
    };

    expect({
      for (final pattern in _homes.keys)
        pattern: [
          for (final MapEntry(key: path, value: source) in sources.entries)
            if (source.contains(RegExp(pattern))) path,
        ]..sort(),
    }, _homes);
  });
}

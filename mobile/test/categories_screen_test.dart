import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/category_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/widgets/category_tile.dart';
import 'package:nudge/core/widgets/field_row.dart';
import 'package:nudge/core/widgets/load_error.dart';
import 'package:nudge/features/categories/categories_screen.dart';
import 'package:nudge/features/categories/category_card.dart';
import 'package:nudge/features/categories/color_dot.dart';
import 'package:nudge/features/categories/color_slider.dart';
import 'package:nudge/features/categories/icon_choice.dart';

import 'pump_today.dart';

// Opens the screen from its row in Settings.
Future<void> _openCategories(WidgetTester tester) async {
  await pumpToday(tester, routed: true);
  await tapAndSettle(tester, find.text('Settings'));
  await tapAndSettle(tester, find.text('Categories'));
  await loadDatabase(tester);
}

Future<void> _enter(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextField, label), text);
  await tester.pumpAndSettle();
}

Future<ItemCategory> _saved(WidgetTester tester, String name) async =>
    (await tester.runAsync(
      () => (testDatabase.select(
        testDatabase.categories,
      )..where((category) => category.name.equals(name))).getSingle(),
    ))!;

bool _canSave(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

Finder _dot(Color color) => find.byWidgetPredicate(
  (widget) => widget is ColorDot && widget.color == color,
);

void main() {
  testWidgets('a new category gets a name, an icon and a color', (
    tester,
  ) async {
    useTallScreen(tester);
    await _openCategories(tester);
    expect(find.byType(CategoryTile), findsNWidgets(14));
    await tapAndSettle(tester, find.text('Create category'));
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(_canSave(tester), isFalse);

    // Upper case and spaces do not make another name.
    await _enter(tester, 'Category name', ' work ');
    expect(
      find.text('You already have a category with this name.'),
      findsOneWidget,
    );
    await _enter(tester, 'Category name', 'Cricket club');

    await tapAndSettle(tester, find.text('Icon'));
    await _enter(tester, 'Search icons, for example gym', 'zzz');
    expect(find.text('No icon found. Try another word.'), findsOneWidget);
    await _enter(tester, 'Search icons, for example gym', 'Bat ');
    await tapAndSettle(
      tester,
      find.byWidgetPredicate(
        (widget) => widget is IconChoice && widget.name == 'Cricket',
      ),
    );
    // The picked icon shows in the Icon row, without its name.
    expect(
      tester
          .widget<CategoryTile>(
            find.descendant(
              of: find.widgetWithText(FieldRow, 'Icon'),
              matching: find.byType(CategoryTile),
            ),
          )
          .icon,
      'Cricket',
    );
    expect(find.text('Cricket'), findsNothing);
    await tapAndSettle(tester, find.text('Color'));
    await tapAndSettle(tester, _dot(categoryPalette[8]));
    await tapAndLoad(tester, find.text('Save'));

    expect(find.byType(CategoryTile), findsNWidgets(15));
    final category = await _saved(tester, 'Cricket club');
    expect(category.icon, 'Cricket');
    expect(Color(category.color), categoryPalette[8]);
    // Last, after "Other".
    expect(
      tester
          .widgetList<CategoryCard>(find.byType(CategoryCard))
          .map((card) => card.name)
          .skip(13),
      ['Other', 'Cricket club', 'Create category'],
    );
  });

  testWidgets('a custom color comes from the hex field or the sliders', (
    tester,
  ) async {
    useTallScreen(tester);
    await _openCategories(tester);
    await tapAndSettle(tester, find.text('Art'));
    await tapAndSettle(tester, find.text('Color'));
    await tapAndSettle(tester, find.text('Custom'));
    final hex = find.widgetWithText(TextField, 'E44456');
    final confirm = find.widgetWithText(TextButton, 'Confirm');

    await tester.enterText(hex, '#12z');
    await tester.pumpAndSettle();
    expect(find.text('Enter 6 characters, 0 to 9 and A to F.'), findsOneWidget);
    expect(tester.widget<TextButton>(confirm).onPressed, isNull);
    await tester.enterText(find.widgetWithText(TextField, '12'), '#00ff00');
    await tester.pumpAndSettle();
    await tapAndSettle(tester, confirm);
    await tapAndSettle(tester, find.text('Color'));
    expect(find.text('#00FF00'), findsOneWidget);

    // Each slider to its start: red, then white, then black.
    await tapAndSettle(tester, find.text('Custom'));
    for (final (label, text) in [
      ('Hue', 'FF0000'),
      ('Saturation', 'FFFFFF'),
      ('Brightness', '000000'),
    ]) {
      await tester.drag(
        find.descendant(
          of: find.widgetWithText(ColorSlider, label),
          matching: find.byType(Slider),
        ),
        const Offset(-800, 0),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, text), findsOneWidget);
    }
    await tapAndSettle(tester, confirm);
    await tapAndLoad(tester, find.text('Save'));
    expect(Color((await _saved(tester, 'Art')).color), Colors.black);
  });

  testWidgets('a deleted category leaves the list, Other cannot be opened', (
    tester,
  ) async {
    useTallScreen(tester);
    await _openCategories(tester);
    await tapAndSettle(tester, find.text('Other'));
    expect(find.text('Save'), findsNothing);

    await tapAndSettle(tester, find.text('Study'));
    await tapAndSettle(tester, find.text('Delete category'));
    await tapAndSettle(tester, find.text('Cancel'));
    await tapAndSettle(tester, find.text('Delete category'));
    expect(
      find.text(
        '"Study" will be deleted. Its habits and tasks move to "Other".',
      ),
      findsOneWidget,
    );
    await tapAndLoad(tester, find.text('Delete'));
    expect(find.text('Study'), findsNothing);
    expect(find.byType(CategoryTile), findsNWidgets(13));
  });

  testWidgets('a failed save keeps the sheet open and says so', (tester) async {
    useTallScreen(tester);
    await _openCategories(tester);
    await failWrites(tester, 'UPDATE', 'categories');
    await tapAndSettle(tester, find.text('Art'));
    await tapAndLoad(tester, find.text('Save'));
    expect(find.text(saveFailedMessage), findsOneWidget);
  });

  testWidgets('a sheet closed during a slow save leaves the screen open', (
    tester,
  ) async {
    useTallScreen(tester);
    await _openCategories(tester);
    await tapAndSettle(tester, find.text('Art'));
    // Other writes wait until this transaction ends.
    final slowWrite = Completer<void>();
    unawaited(testDatabase.transaction(() => slowWrite.future));
    await tester.tap(find.text('Save'));
    await tester.tapAt(Offset.zero);
    slowWrite.complete();
    await loadDatabase(tester);
    expect(find.text('Save'), findsNothing);
    expect(find.byType(CategoriesScreen), findsOneWidget);
  });

  testWidgets('categories that cannot be read show an error', (tester) async {
    await pumpToday(tester, routed: true);
    await tester.runAsync(
      () => testDatabase.customStatement('DROP TABLE categories'),
    );
    await tapAndSettle(tester, find.text('Settings'));
    await tapAndSettle(tester, find.text('Categories'));
    await loadDatabase(tester);
    expect(find.byType(LoadError), findsOneWidget);
  });

  testWidgets('every part fits a small phone with large text', (tester) async {
    useLargeText(tester);
    await pumpToday(tester, home: const CategoriesScreen());
    await loadDatabase(tester);
    await tapAndSettle(tester, find.text('Art'));
    await tester.ensureVisible(find.text('Color'));
    await tapAndSettle(tester, find.text('Color'));
    await tester.ensureVisible(find.text('Custom'));
    await tapAndSettle(tester, find.text('Custom'));
    expect(tester.takeException(), isNull);
    await tapAndSettle(tester, find.text('Cancel'));
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Icon'));
    expect(find.byType(IconChoice), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

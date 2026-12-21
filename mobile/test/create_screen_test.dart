import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/features/create/create_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('recurrence rule drops unused fields', () {
    expect(const Recurrence().toRule(), '{"type":"daily"}');
    expect(
      const Recurrence(type: RepeatType.weekdays, days: {3, 1}).toRule(),
      '{"type":"weekdays","days":[1,3]}',
    );
    expect(
      const Recurrence(type: RepeatType.times, count: 2).toRule(),
      '{"type":"times","count":2,"period":"week"}',
    );
  });

  testWidgets('saves a habit with defaults', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: CreateScreen(kind: 'habit')),
      ),
    );
    await tester.pumpAndSettle();
    bool titleFocused() => tester
        .widget<EditableText>(find.byType(EditableText).first)
        .focusNode
        .hasFocus;
    expect(titleFocused(), isTrue);

    expect(find.text('New habit'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();
    expect(find.text('4/50'), findsOneWidget);

    await tester.tap(find.text('Priority'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('P2'));
    await tester.pumpAndSettle();
    expect(titleFocused(), isFalse);

    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    final rows = await tester.runAsync(() => db.select(db.actions).get());

    expect(rows!.single.title, 'Read');
    expect(rows.single.kind, 'habit');
    expect(rows.single.priority, 2);
    expect(rows.single.reminder, 'none');
  });
}

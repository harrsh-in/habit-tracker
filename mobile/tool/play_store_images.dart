import 'dart:io';
import 'dart:ui';

import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_values.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_name.dart';
import 'package:nudge/core/app_theme.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/entries.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/internet.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/open_item.dart';
import 'package:nudge/core/recurrence.dart';
import 'package:nudge/core/reminder.dart';
import 'package:nudge/core/router.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/features/create/save_action.dart';

import '../test/close_database.dart';

// Draws the pictures of the Google Play listing from the real screens, with sample data and no phone. Run it on a Mac, from mobile/, after a change of the look: flutter test tool/play_store_images.dart
const _folder = '../docs/play-store';
const _font = 'Roboto';
const _done = ItemStatus.done;
const _failed = ItemStatus.failed;
const _skipped = ItemStatus.skipped;

final _now = DateTime(2026, 12, 22, 17, 45);
final _pictureKey = GlobalKey();

typedef _Shot = ({
  String file,
  String caption,
  Brightness brightness,
  Future<void> Function(WidgetTester tester, ProviderContainer container) open,
});

final _shots = <_Shot>[
  (
    file: '1-today',
    caption: 'Your whole day in one list',
    brightness: Brightness.light,
    open: (_, _) async {},
  ),
  (
    file: '2-mark',
    caption: 'Mark it in two taps',
    brightness: Brightness.dark,
    open: (tester, _) => _tap(tester, 'Gym'),
  ),
  (
    file: '3-repeat',
    caption: 'Repeat it your way',
    brightness: Brightness.light,
    open: (tester, container) async {
      await _openItem(tester, container, 'Gym', HabitTab.edit);
      await _tap(tester, 'Repeat');
    },
  ),
  (
    file: '4-plans',
    caption: 'Every plan, month by month',
    brightness: Brightness.dark,
    open: (tester, _) => _tap(tester, 'Plans'),
  ),
  (
    file: '5-statistics',
    caption: 'See how you are doing',
    brightness: Brightness.light,
    open: (tester, container) =>
        _openItem(tester, container, 'Read 10 pages', HabitTab.stats),
  ),
  (
    file: '6-dark',
    caption: 'Light or dark, you choose',
    brightness: Brightness.dark,
    open: (_, _) async {},
  ),
];

void main() {
  setUpAll(() async {
    final fonts =
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    for (final (family, files) in [
      (_font, ['Roboto-Regular.ttf', 'Roboto-Medium.ttf']),
      ('MaterialIcons', ['MaterialIcons-Regular.otf']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(
          File('$fonts/$file').readAsBytes().then(ByteData.sublistView),
        );
      }
      await loader.load();
    }
  });

  testWidgets('feature graphic', (tester) async {
    _setScreen(tester, const Size(1024, 500), pixelRatio: 1);
    final icon = FileImage(File('$_folder/icon.png'));
    // The picture is built in real async too, as a file that starts to load in fake async never arrives.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        _Picture(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image(image: icon, width: 380),
              const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(appName, style: TextStyle(fontSize: 52)),
                  Text(
                    'Your daily routine planner',
                    style: TextStyle(fontSize: 34),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await precacheImage(icon, tester.element(find.byType(Image)));
    });
    await tester.pumpAndSettle();
    await _save(tester, 'feature-graphic', pixelRatio: 1);
  });

  for (final shot in _shots) {
    testWidgets(
      shot.file,
      (tester) => withClock(Clock.fixed(_now), () async {
        // Larger than the picture, so that six items fit on Today.
        const screen = Size(405, 720);
        _setScreen(tester, const Size(360, 640), pixelRatio: 3);
        final database = AppDatabase(NativeDatabase.memory());
        addTearDown(() => closeDatabase(tester, database));
        await tester.runAsync(() => _addSampleData(database));
        final container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(database),
            isOnlineProvider.overrideWith((_) => Stream.value(true)),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: _Picture(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        shot.caption,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 540,
                    child: FittedBox(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(largeRadius),
                        child: SizedBox.fromSize(
                          size: screen,
                          child: MediaQuery(
                            data: const MediaQueryData(size: screen),
                            child: MaterialApp.router(
                              debugShowCheckedModeBanner: false,
                              theme: _theme(shot.brightness),
                              routerConfig: container.read(routerProvider),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: space24),
                ],
              ),
            ),
          ),
        );
        await _load(tester);
        await shot.open(tester, container);
        await _load(tester);
        // 2160 x 3840, as 3840 px is the longest side Google Play takes.
        await _save(tester, 'screenshots/${shot.file}', pixelRatio: 6);
      }),
    );
  }
}

// The theme of the app. Its titles and buttons name no font, so the phone uses Roboto, but a test draws boxes.
ThemeData _theme(Brightness brightness) {
  final theme = appTheme(brightness);
  return theme.copyWith(
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
        fontFamily: _font,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: theme.filledButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(rowStyle.copyWith(fontFamily: _font)),
      ),
    ),
  );
}

// White on the accent, as on the app icon.
class _Picture extends StatelessWidget {
  const _Picture({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    key: _pictureKey,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: AppColors.light.highlight,
        child: DefaultTextStyle(
          style: TextStyle(
            fontFamily: _font,
            color: AppColors.light.onHighlight,
          ),
          child: child,
        ),
      ),
    ),
  );
}

void _setScreen(WidgetTester tester, Size size, {required double pixelRatio}) {
  tester.view
    ..devicePixelRatio = pixelRatio
    ..physicalSize = size * pixelRatio;
  addTearDown(tester.view.reset);
}

// Waits for the database to answer (real async), then draws the result.
Future<void> _load(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await _load(tester);
}

Future<void> _openItem(
  WidgetTester tester,
  ProviderContainer container,
  String title,
  HabitTab tab,
) async {
  final item = await tester.runAsync(
    () => _itemNamed(container.read(databaseProvider), title),
  );
  if (item == null) return;
  openItem(container.read(routerProvider), item, tab).ignore();
  await _load(tester);
}

Future<ActionItem> _itemNamed(AppDatabase database, String title) =>
    (database.select(
      database.actions,
    )..where((action) => action.title.equals(title))).getSingle();

// Google Play takes no transparency here, and Flutter only writes PNG files with it, so sips of macOS makes a JPEG.
Future<void> _save(
  WidgetTester tester,
  String name, {
  required double pixelRatio,
}) => tester.runAsync(() async {
  final boundary =
      _pictureKey.currentContext?.findRenderObject() as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: pixelRatio);
  final bytes = await image.toByteData(format: ImageByteFormat.png);
  image.dispose();
  final png = File('$_folder/$name.png');
  await png.create(recursive: true);
  await png.writeAsBytes(Uint8List.sublistView(bytes as ByteData));
  final result = await Process.run('sips', [
    ...['-s', 'format', 'jpeg', '-s', 'formatOptions', 'best'],
    ...[png.path, '--out', '$_folder/$name.jpg'],
  ]);
  await png.delete();
  expect(result.exitCode, 0, reason: '${result.stderr}');
});

Future<void> _addSampleData(AppDatabase database) async {
  // [marks] and [amounts] repeat over the scheduled days since [start]. The last scheduled day is today, which gets [todayMark] or [todayAmount].
  Future<void> add(
    String title,
    String categoryId, {
    ActionKind kind = ActionKind.habit,
    DateTime? start,
    int priority = defaultPriority,
    (int, int)? time,
    Reminder reminder = Reminder.none,
    Recurrence recurrence = const Recurrence(),
    double? target,
    String? unit,
    List<ItemStatus> marks = const [],
    ItemStatus? todayMark,
    List<double> amounts = const [],
    double? todayAmount,
  }) async {
    final firstDay = start ?? DateUtils.dateOnly(_now);
    await saveAction(
      database,
      title: title,
      kind: kind,
      start: firstDay,
      priority: priority,
      categoryId: categoryId,
      recurrence: recurrence,
      reminder: switch (time) {
        (final hour, final minute) => (
          time: TimeOfDay(hour: hour, minute: minute),
          reminder: reminder,
        ),
        null => null,
      },
      target: target,
      unit: unit,
    );
    final ActionItem(:actionId) = await _itemNamed(database, title);
    var index = 0;
    for (
      var day = firstDay;
      day.isBefore(_now);
      day = DateUtils.addDaysToDate(day, 1)
    ) {
      if (!recurrence.occursOn(day)) continue;
      final isToday = DateUtils.isSameDay(day, _now);
      if (target != null) {
        final amount = isToday ? todayAmount : amounts[index % amounts.length];
        if (amount != null) {
          await saveAmount(
            database,
            actionId,
            day,
            amount: amount,
            target: target,
          );
        }
      } else if (isToday ? todayMark : marks[index % marks.length]
          case final status?) {
        await saveEntry(database, actionId, day, status: status);
      }
      index++;
    }
  }

  await add(
    'Morning ride',
    'sports',
    start: DateTime(2026, 11, 2),
    time: (6, 30),
    reminder: Reminder.alarm,
    target: 10,
    unit: 'km',
    amounts: [12, 10, 14, 10.5, 4, 11, 15],
    todayAmount: 12,
  );
  await add(
    'Meditate',
    'meditation',
    start: DateTime(2026, 11, 20),
    time: (7, 15),
    marks: [_failed, _done, _done, _skipped, _done, _done, _done, _done],
    todayMark: _done,
  );
  await add(
    'No sugar',
    'quit',
    start: DateTime(2026, 12),
    time: (13, 30),
    marks: [_done, _done, _failed, _done, _done, _skipped],
    todayMark: _failed,
  );
  await add(
    'Read 10 pages',
    'study',
    start: DateTime(2026, 10, 5),
    time: (21, 30),
    reminder: Reminder.notification,
    marks: [
      ...[_done, _done, _done, _failed, _done],
      ...[_done, _skipped, _done, _done, _done],
    ],
  );
  await add(
    'Gym',
    'health',
    start: DateTime(2026, 11, 3),
    time: (18, 0),
    recurrence: const Recurrence(type: RepeatType.weekdays, days: {2, 4, 6}),
    marks: [_done, _done, _failed, _done],
  );
  await add(
    'Drink water',
    'nutrition',
    start: DateTime(2026, 12),
    target: 8,
    unit: 'glasses',
    amounts: [8, 6, 9, 8, 8],
    todayAmount: 5,
  );
  await add(
    'Water the plants',
    'home',
    kind: ActionKind.recurring,
    start: DateTime(2026, 12),
    time: (8, 0),
    marks: [_done],
    todayMark: _skipped,
  );
  await add(
    'Pay electricity bill',
    'finance',
    kind: ActionKind.oneOff,
    priority: 1,
    time: (11, 0),
    reminder: Reminder.notification,
    todayMark: _done,
  );
}

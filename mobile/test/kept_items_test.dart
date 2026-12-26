import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/item_status.dart';
import 'package:nudge/core/pro/kept_items.dart';

import 'habit_fixtures.dart';

ActionItem _habit(String actionId, {int priority = 4}) =>
    habitItem(priority: priority).copyWith(actionId: actionId);

ActionItem _task(String actionId) =>
    _habit(actionId).copyWith(kind: ActionKind.oneOff, startDate: '2026-12-20');

Entry _mark(
  String actionId,
  String date, [
  ItemStatus status = ItemStatus.done,
]) => entry(date, status).copyWith(actionId: actionId);

// The day each [_task] is for.
Entry _done(String actionId) => _mark(actionId, '2026-12-20');

// Five habits, so one more item is one too many.
final _five = [
  for (final actionId in ['a', 'b', 'c', 'd', 'e']) _habit(actionId),
];

Set<String> _over(
  List<ActionItem> items, {
  List<Entry> entries = const [],
  Map<String, int> lastMarks = const {},
  Set<String> chosen = const {},
  Set<String> locked = const {},
}) => itemsOverLimit(
  items,
  entries: entries,
  lastMarks: lastMarks,
  chosen: chosen,
  locked: locked,
  today: testToday,
);

void main() {
  test('five items are free', () {
    expect(_over(_five), isEmpty);
  });

  test('the most days with a result in the last 30 days stay', () {
    List<Entry> marks(String date, ItemStatus status) => [
      for (final item in _five) _mark(item.actionId, '2026-12-21'),
      _mark('f', date, status),
    ];
    final items = [..._five, _habit('f', priority: 1)];
    for (final (date, status, locked) in [
      ('2026-11-23', ItemStatus.skipped, 'e'),
      ('2026-11-22', ItemStatus.done, 'f'),
      ('2026-12-23', ItemStatus.skipped, 'f'),
      ('2026-12-21', ItemStatus.pending, 'f'),
      ('2026-12-21', ItemStatus.failed, 'e'),
    ]) {
      expect(_over(items, entries: marks(date, status)), {
        locked,
      }, reason: '$date $status');
    }
    // A number below the target is a result too.
    expect(
      _over(
        items,
        entries: [
          ...marks('2026-12-21', ItemStatus.pending).take(5),
          _mark(
            'f',
            '2026-12-21',
            ItemStatus.pending,
          ).copyWith(amount: const Value(1)),
        ],
      ),
      {'e'},
    );
  });

  test('then the latest mark, then the higher priority', () {
    final items = [..._five, _habit('f', priority: 1)];
    expect(_over(items), {'e'});
    expect(
      _over(items, lastMarks: {for (final item in _five) item.actionId: 1}),
      {'f'},
    );
  });

  test('chosen ones come first, then the open ones, then the rank', () {
    final items = [..._five, _habit('f'), _habit('g')];
    const marks = {'f': 2, 'g': 1};
    expect(_over(items, lastMarks: marks), {'d', 'e'});
    expect(_over(items, lastMarks: marks, chosen: {'e'}), {'c', 'd'});
    // With locks in place the open ones stay open, however the locked ones rank.
    expect(_over(items, lastMarks: marks, locked: {'f', 'g'}), {'f', 'g'});
    expect(_over(items, lastMarks: marks, locked: {'f', 'g'}, chosen: {'g'}), {
      'e',
      'f',
    });
  });

  test('only the extra finished tasks are locked, the oldest first', () {
    final items = [..._five.take(4), _task('x'), _task('y'), _task('z')];
    final entries = [_done('x'), _done('y'), _done('z')];
    expect(
      _over(items, entries: entries, lastMarks: {'x': 1, 'y': 3, 'z': 2}),
      {'x', 'z'},
    );
    // Choosing a finished one does not lock a new item in its place.
    expect(
      _over([..._five, _task('x')], entries: [_done('x')], chosen: {'x'}),
      {'x'},
    );
  });

  test('a failed task still takes a place', () {
    expect(
      _over(
        [..._five, _task('x')],
        entries: [_mark('x', '2026-12-20', ItemStatus.failed)],
      ),
      {'e'},
    );
  });

  test('a task finished while open stays, as a locked item waits', () {
    final items = [..._five.take(4), _task('x'), _habit('g')];
    expect(_over(items, entries: [_done('x')], locked: {'g'}), {'g'});
    // A new item needs the place.
    expect(_over(items, entries: [_done('x')]), {'x'});
  });
}

import 'dart:convert';

import 'package:http/http.dart';

const _keys = {
  'categories': ['categoryId'],
  'actions': ['actionId'],
  'actionEntries': ['actionId', 'date'],
  'activities': ['activityId'],
};

// Stands in for the sync paths of the API: keeps the last write of each row, under the number of its push.
class FakeSync {
  var change = 0;
  // How many pushes fit on a page of a pull.
  var pushesPerPage = 1000;
  // The table whose rows are refused.
  String? refused;
  final _saved =
      <String, ({int change, String table, Map<String, dynamic> row})>{};

  Iterable<Map<String, dynamic>> rows(String table) => [
    for (final saved in _saved.values)
      if (saved.table == table) saved.row,
  ];

  Response answer(Request request) => Response(
    jsonEncode(
      request.method == 'GET'
          ? _pull(int.parse(request.url.queryParameters['after'] ?? ''))
          : _push(jsonDecode(request.body) as Map<String, dynamic>),
    ),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Map<String, Object?> _push(Map<String, dynamic> batch) {
    change++;
    for (final MapEntry(key: table, value: keys) in _keys.entries) {
      if (table == refused) continue;
      for (final row in (batch[table] as List).cast<Map<String, dynamic>>()) {
        final key = [table, for (final key in keys) row[key]].join(' ');
        final old = _saved[key]?.row['updatedAt'] as String?;
        if (old != null && old.compareTo(row['updatedAt'] as String) >= 0) {
          continue;
        }
        _saved[key] = (change: change, table: table, row: row);
      }
    }
    return {
      'change': change,
      'rejected': {
        for (final table in _keys.keys)
          table: [
            if (table == refused)
              for (final (index, _) in (batch[table] as List).indexed) index,
          ],
      },
    };
  }

  Map<String, Object?> _pull(int after) {
    final last = after + pushesPerPage;
    final hasMore = change > last;
    return {
      'change': hasMore ? last : change,
      'hasMore': hasMore,
      for (final table in _keys.keys)
        table: [
          for (final saved in _saved.values)
            if (saved.table == table &&
                saved.change > after &&
                saved.change <= last)
              saved.row,
        ],
    };
  }
}

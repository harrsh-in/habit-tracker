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
  // How many results and activities fit on a page of a pull, before the rest of its last day.
  var rowsPerPage = 1000;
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
          ? _pull(
              int.parse(request.url.queryParameters['after'] ?? ''),
              request.url.queryParameters['before'],
            )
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

  // As the API: the newest days first, and every changed category and action on each page.
  Map<String, Object?> _pull(int after, String? before) {
    final left = [
      for (final saved in _saved.values)
        if (saved.change > after &&
            (before == null ||
                switch (saved.row['date']) {
                  final String date => date.compareTo(before) < 0,
                  _ => true,
                }))
          saved,
    ];
    final dates = [
      for (final saved in left)
        if (saved.row['date'] case final String date) date,
    ]..sort((first, second) => second.compareTo(first));
    final oldest = dates.length > rowsPerPage ? dates[rowsPerPage] : null;
    return {
      'change': change,
      'before': oldest,
      for (final table in _keys.keys)
        table: [
          for (final saved in left)
            if (saved.table == table &&
                (oldest == null ||
                    switch (saved.row['date']) {
                      final String date => date.compareTo(oldest) >= 0,
                      _ => true,
                    }))
              saved.row,
        ],
    };
  }
}

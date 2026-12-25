import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:nudge/core/database.dart';

// Rows on their way to or from the server.
typedef SyncRows = ({
  List<ItemCategory> categories,
  List<ActionItem> actions,
  List<Entry> entries,
  List<Activity> activities,
});

extension SyncRowsJson on SyncRows {
  int get length =>
      categories.length + actions.length + entries.length + activities.length;

  bool get isEmpty => length == 0;

  Map<String, Object?> toServer() => {
    'categories': [...categories.map(_toServer)],
    'actions': [...actions.map(_toServer)],
    'actionEntries': [...entries.map(_toServer)],
    'activities': [...activities.map(_toServer)],
  };
}

SyncRows rowsFromServer(Map<String, dynamic> json) {
  List<Row> read<Row>(String table, Row Function(Map<String, dynamic>) make) =>
      [
        for (final row in json[table] as List<dynamic>)
          make(_toPhone(row as Map<String, dynamic>)),
      ];
  return (
    categories: read('categories', ItemCategory.fromJson),
    actions: read('actions', ActionItem.fromJson),
    entries: read('actionEntries', Entry.fromJson),
    activities: read('activities', Activity.fromJson),
  );
}

// The phone keeps moments as milliseconds and a repeat rule as text. The server has a date and an object.
const _moments = {'createdAt', 'updatedAt', 'deletedAt', 'changedAt'};

Map<String, Object?> _toServer(DataClass row) => {
  for (final MapEntry(:key, :value) in row.toJson().entries)
    if (key != 'syncedAt')
      key: switch (value) {
        final int moment when _moments.contains(key) =>
          DateTime.fromMillisecondsSinceEpoch(
            moment,
            isUtc: true,
          ).toIso8601String(),
        final String rule when key == 'recurrenceRule' => jsonDecode(rule),
        _ => value,
      },
};

Map<String, dynamic> _toPhone(Map<String, dynamic> row) {
  final read = {
    for (final MapEntry(:key, :value) in row.entries)
      key: switch (value) {
        final String moment when _moments.contains(key) => DateTime.parse(
          moment,
        ).millisecondsSinceEpoch,
        final Map<String, dynamic> rule => jsonEncode(rule),
        _ => value,
      },
  };
  // It is on the server already.
  return {...read, 'syncedAt': read['updatedAt'] ?? read['changedAt']};
}

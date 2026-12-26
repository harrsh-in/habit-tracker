import 'package:nudge/core/database.dart';

// The sample item with [title], which the tools mark after they add it.
Future<ActionItem> itemNamed(AppDatabase database, String title) =>
    (database.select(
      database.actions,
    )..where((action) => action.title.equals(title))).getSingle();

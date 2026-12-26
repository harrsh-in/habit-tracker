import 'package:nudge/core/database.dart';

// Changes the stored item [actionId].
Future<void> updateAction(
  AppDatabase database,
  String actionId,
  ActionsCompanion changes,
) => (database.update(
  database.actions,
)..where((action) => action.actionId.equals(actionId))).write(changes);

import 'package:nudge/core/database.dart';
import 'package:nudge/core/home_widget/sync_home_widget.dart';
import 'package:nudge/core/notifications/sync_notifications.dart';

// Brings all that Android shows outside the app in step with the database.
Future<void> syncPhone(AppDatabase database) async {
  await syncHomeWidget(database);
  await syncNotifications(database);
}

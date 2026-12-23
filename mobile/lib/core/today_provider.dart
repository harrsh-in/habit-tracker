import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/now_provider.dart';
import 'package:material_ui/material_ui.dart';

// Today's date for screens that stay open: it moves on at midnight, so a screen left open overnight shows the new day.
final todayProvider = Provider<DateTime>(
  (providerRef) => DateUtils.dateOnly(providerRef.watch(nowProvider)),
);

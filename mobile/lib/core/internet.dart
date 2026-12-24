import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The other side is InternetStatus.kt.
const internetChannel = EventChannel('nudge/internet');

// Whether the internet works. It can be wrong for a moment, so it only informs: a request is always tried.
final isOnlineProvider = StreamProvider<bool>(
  (_) => internetChannel.receiveBroadcastStream().cast<bool>(),
);

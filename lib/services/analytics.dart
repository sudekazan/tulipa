import 'package:flutter/foundation.dart';

/// Counts what happens in the game. Never pass anything about the player.
abstract class Analytics {
  void log(String event, [Map<String, Object> details = const {}]);
}

/// Only prints. No counting service is chosen yet, so nothing leaves the phone.
class LocalAnalytics implements Analytics {
  const LocalAnalytics();

  @override
  void log(String event, [Map<String, Object> details = const {}]) {
    if (kDebugMode) debugPrint('event: $event $details');
  }
}

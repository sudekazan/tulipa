import 'package:aptabase_flutter/aptabase_flutter.dart';
import 'package:flutter/foundation.dart';

/// Counts what happens in the game. Never pass anything about the player.
abstract class Analytics {
  /// Counts with Aptabase when there is an [appKey], and only prints without.
  factory Analytics.forKey(String appKey) =>
      appKey.isEmpty ? const LocalAnalytics() : AptabaseAnalytics(appKey);

  void log(String event, [Map<String, Object> details = const {}]);
}

/// Only prints, so nothing leaves the phone.
class LocalAnalytics implements Analytics {
  const LocalAnalytics();

  @override
  void log(String event, [Map<String, Object> details = const {}]) {
    if (kDebugMode) debugPrint('event: $event $details');
  }
}

/// Sends events without anything that identifies the player or the phone.
class AptabaseAnalytics implements Analytics {
  AptabaseAnalytics(String appKey) : _ready = _start(appKey);

  final Future<bool> _ready;

  static Future<bool> _start(String appKey) async {
    try {
      await Aptabase.init(appKey);
      return true;
    } catch (error) {
      debugPrint('Counting is not available: $error');
      return false;
    }
  }

  @override
  void log(String event, [Map<String, Object> details = const {}]) =>
      _send(event, details).ignore();

  Future<void> _send(String event, Map<String, Object> details) async {
    if (!await _ready) return;
    await Aptabase.instance.trackEvent(event, {
      // Aptabase only knows text and numbers.
      for (final MapEntry(:key, :value) in details.entries)
        key: value is bool ? '$value' : value,
    });
  }
}

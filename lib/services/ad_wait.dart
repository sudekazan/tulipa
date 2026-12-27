import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Waits until a full-screen ad is gone, also when the ad provider forgets to
/// say so. Otherwise the player would be stuck on a screen without buttons.
class AdWait {
  /// An ad that has not opened by now will not open.
  static const openLimit = Duration(seconds: 10);

  /// How long an ad may take to cover the game after it said it opened.
  static const settleTime = Duration(seconds: 2);

  final _closed = Completer<void>();
  Timer? _timer;
  bool _isCovering = false;

  bool get wasShown => _wasShown;
  bool _wasShown = false;

  /// Calls [show] and finishes when the player is back in the game.
  Future<void> run(Future<void> Function() show) async {
    _timer = Timer(openLimit, close);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    try {
      await show();
    } catch (error) {
      debugPrint('Ad did not show: $error');
      close();
    }
    await _closed.future;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _timer?.cancel();
  }

  /// Call when the provider says that the ad opened.
  void shown() {
    if (_closed.isCompleted) return;
    _wasShown = true;
    _timer?.cancel();
    _timer = Timer(settleTime, () => _isCovering = true);
  }

  /// Call when the provider says that the ad closed or could not open.
  void close() {
    if (!_closed.isCompleted) _closed.complete();
  }

  /// An ad on top catches every touch. One that gets through means it is gone.
  void _onPointer(PointerEvent event) {
    if (_isCovering && event is PointerDownEvent) close();
  }
}

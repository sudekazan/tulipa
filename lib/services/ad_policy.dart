import '../app/store.dart';

/// Decides when an interstitial ad may be shown.
class AdPolicy {
  AdPolicy(this._store, {this._clock = DateTime.now});

  static const adFreeLevels = 5;
  static const minGap = Duration(minutes: 3);
  static const _lastAdKey = 'lastAd';

  final Store _store;
  final DateTime Function() _clock;

  /// Whether an interstitial may follow winning [level].
  bool mayShowInterstitial(int level) {
    if (level <= adFreeLevels) return false;
    final last = _store.readInt(_lastAdKey);
    if (last == null) return true;
    final gap = _clock().difference(DateTime.fromMillisecondsSinceEpoch(last));
    // `abs`, so that setting the phone's clock back does not stop ads forever.
    return gap.abs() >= minGap;
  }

  /// Call when any ad was shown. Rewarded ads restart the wait as well.
  void adShown() => _store.write(_lastAdKey, _clock().millisecondsSinceEpoch);
}

import 'dart:async';
import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_policy.dart';
import 'ad_wait.dart';
import 'ads.dart';

/// Google's public test ads. The real ids come in just before the release.
abstract final class _AdIds {
  static final interstitial = Platform.isIOS
      ? 'ca-app-pub-3940256099942544/4411468910'
      : 'ca-app-pub-3940256099942544/1033173712';
  static final rewarded = Platform.isIOS
      ? 'ca-app-pub-3940256099942544/1712485313'
      : 'ca-app-pub-3940256099942544/5224354917';
}

class GoogleAds extends Ads {
  GoogleAds(this._policy, {required this.onAdVisible});

  /// AdMob throws loaded ads away after an hour.
  static const _maxAge = Duration(minutes: 55);

  /// The error code for "no connection", the same on iOS and Android.
  static const _networkError = 2;

  /// The same for the consent form, where the platforms differ.
  static final _consentNetworkError = Platform.isIOS ? 3 : 2;

  final AdPolicy _policy;

  /// Called with true when an ad covers the game and false when it is gone.
  final void Function(bool visible) onAdVisible;

  Future<void>? _started;
  _Loaded<InterstitialAd>? _interstitial;
  _Loaded<RewardedAd>? _rewarded;
  bool _loadingInterstitial = false;
  bool _loadingRewarded = false;
  Timer? _retry;
  int _failures = 0;

  RewardedStatus _status = RewardedStatus.loading;
  @override
  RewardedStatus get rewardedStatus => _status;

  @override
  Future<void> start() => _started ??= _start();

  Future<void> _start() async {
    final isOffline = !await _askConsent();
    if (!await ConsentInformation.instance.canRequestAds()) {
      _setStatus(
        isOffline ? RewardedStatus.offline : RewardedStatus.unavailable,
      );
      _started = null;
      // Without a connection it is worth another try. Otherwise it waits until
      // the next game opens, so nobody is asked over and over.
      if (isOffline) _retry = Timer(const Duration(seconds: 30), start);
      return;
    }
    if (Platform.isIOS &&
        await AppTrackingTransparency.trackingAuthorizationStatus ==
            TrackingStatus.notDetermined) {
      // Ads work with either answer.
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
    await MobileAds.instance.initialize();
    _load();
  }

  /// Shows the consent form where the law asks for one (Europe).
  /// False when there was no connection to find out.
  Future<bool> _askConsent() async {
    final updated = Completer<bool>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => updated.complete(true),
      (error) {
        debugPrint('Consent update failed: ${error.message}');
        updated.complete(error.errorCode != _consentNetworkError);
      },
    );
    if (!await updated.future) return false;
    final closed = Completer<void>();
    await ConsentForm.loadAndShowConsentFormIfRequired((error) {
      if (error != null) debugPrint('Consent form failed: ${error.message}');
      closed.complete();
    });
    await closed.future;
    return true;
  }

  void _load() {
    _loadInterstitial();
    _loadRewarded();
  }

  void _loadInterstitial() {
    if (_loadingInterstitial || (_interstitial?.isFresh ?? false)) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: _AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitial = _Loaded(ad);
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          _loadFailed(error);
        },
      ),
    );
  }

  void _loadRewarded() {
    if (_loadingRewarded || (_rewarded?.isFresh ?? false)) return;
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: _AdIds.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingRewarded = false;
          _failures = 0;
          _rewarded = _Loaded(ad);
          _setStatus(RewardedStatus.ready);
        },
        onAdFailedToLoad: (error) {
          _loadingRewarded = false;
          _setStatus(
            error.code == _networkError
                ? RewardedStatus.offline
                : RewardedStatus.unavailable,
          );
          _loadFailed(error);
        },
      ),
    );
  }

  /// Tries again after 15, 30, 60… seconds, at most every 4 minutes.
  void _loadFailed(LoadAdError error) {
    debugPrint('Ad did not load: ${error.code} ${error.message}');
    if (_retry?.isActive ?? false) return;
    final seconds = 15 * (1 << _failures.clamp(0, 4));
    _failures++;
    _retry = Timer(Duration(seconds: seconds), _load);
  }

  @override
  Future<bool> showRewarded() async {
    final loaded = _rewarded;
    if (loaded == null || !loaded.isFresh) {
      _rewarded = null;
      _setStatus(RewardedStatus.loading);
      _loadRewarded();
      return false;
    }
    _rewarded = null;
    _setStatus(RewardedStatus.loading);

    var earned = false;
    final wait = AdWait();
    loaded.ad.fullScreenContentCallback = _callbacks(wait);
    await wait.run(
      () => loaded.ad.show(onUserEarnedReward: (_, _) => earned = true),
    );
    _finish(loaded.ad, wait);
    _loadRewarded();
    return earned;
  }

  @override
  Future<bool> showInterstitialAfter(int level) async {
    if (!_policy.mayShowInterstitial(level)) return false;
    final loaded = _interstitial;
    _interstitial = null;
    var wasShown = false;
    if (loaded != null && loaded.isFresh) {
      final wait = AdWait();
      loaded.ad.fullScreenContentCallback = _callbacks(wait);
      await wait.run(loaded.ad.show);
      _finish(loaded.ad, wait);
      wasShown = wait.wasShown;
    }
    if (_started != null) _loadInterstitial();
    return wasShown;
  }

  /// Tidies up after an ad, also when its callbacks did not come.
  void _finish(Ad ad, AdWait wait) {
    if (wait.wasShown) {
      onAdVisible(false);
    } else {
      // It must not pop up later, in the middle of a level.
      ad.dispose();
    }
  }

  FullScreenContentCallback<T> _callbacks<T extends Ad>(AdWait wait) =>
      FullScreenContentCallback<T>(
        onAdShowedFullScreenContent: (_) {
          wait.shown();
          _policy.adShown();
          onAdVisible(true);
        },
        onAdDismissedFullScreenContent: (ad) {
          // The wait counts from the end of the ad.
          _policy.adShown();
          ad.dispose();
          wait.close();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          debugPrint('Ad did not show: ${error.message}');
          wait.close();
        },
      );

  @override
  Future<bool> showPrivacyOptions() async {
    final status = await ConsentInformation.instance
        .getPrivacyOptionsRequirementStatus();
    if (status != PrivacyOptionsRequirementStatus.required) return false;
    final closed = Completer<void>();
    await ConsentForm.showPrivacyOptionsForm((error) {
      if (error != null) debugPrint('Privacy form failed: ${error.message}');
      closed.complete();
    });
    await closed.future;
    return true;
  }

  void _setStatus(RewardedStatus status) {
    if (status == _status) return;
    _status = status;
    notifyListeners();
  }
}

class _Loaded<T extends Ad> {
  _Loaded(this.ad);

  final T ad;
  final _loadedAt = DateTime.now();

  bool get isFresh => DateTime.now().difference(_loadedAt) < GoogleAds._maxAge;
}

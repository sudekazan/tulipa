import 'package:flutter/foundation.dart';

enum RewardedStatus { loading, ready, offline, unavailable }

/// The ads of the game. Listeners hear when [rewardedStatus] changes.
abstract class Ads extends ChangeNotifier {
  RewardedStatus get rewardedStatus;

  /// Asks for consent where needed and gets the first ads ready.
  /// Calling it again does nothing.
  Future<void> start();

  /// Shows the ad the player asked for. True only when the ad provider says
  /// that the reward was earned.
  Future<bool> showRewarded();

  /// Shows an interstitial after winning [level] if the rules allow it and one
  /// is ready. Finishes when the player is back. True when an ad was shown.
  Future<bool> showInterstitialAfter(int level);

  /// Lets the player change their ad consent. False if there is none to change.
  Future<bool> showPrivacyOptions();
}

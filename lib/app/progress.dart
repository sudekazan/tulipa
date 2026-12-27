import 'package:flutter/foundation.dart';

import '../game/game_state.dart';
import '../game/level_spec.dart';
import '../game/motif.dart';
import 'store.dart';

/// How far the player is, and games left halfway.
class Progress extends ChangeNotifier {
  Progress(this._store)
    : _level = _store.readInt(_levelKey) ?? 1,
      _dailyStreak = _store.readInt(_streakKey) ?? 0,
      _lastDaily = _store.readInt(_lastDailyKey),
      _freeHintUsed = _store.readBool(_freeHintKey) ?? false,
      _coveredTipShown = _store.readBool(_coveredTipKey) ?? false,
      _reminderOffered = _store.readBool(_reminderOfferKey) ?? false,
      _reviewAsked = _store.readBool(_reviewKey) ?? false;

  static const _levelKey = 'level';
  static const _streakKey = 'dailyStreak';
  static const _lastDailyKey = 'lastDaily';
  static const _freeHintKey = 'freeHintUsed';
  static const _coveredTipKey = 'coveredTipShown';
  static const _reminderOfferKey = 'reminderOffered';
  static const _reviewKey = 'reviewAsked';
  static const _levelGameKey = 'game.level';
  static const _dailyGameKey = 'game.daily';

  final Store _store;
  int _level;
  int _dailyStreak;

  /// [dailySeed] of the last daily puzzle that was finished.
  int? _lastDaily;

  /// The first hint of all costs nothing, so the player sees what it does.
  bool _freeHintUsed;
  bool get hasFreeHint => !_freeHintUsed;
  void useFreeHint() => _store.write(_freeHintKey, _freeHintUsed = true);

  /// Whether the player was told why a dark tile cannot be picked.
  bool _coveredTipShown;
  bool get coveredTipShown => _coveredTipShown;
  void markCoveredTip() =>
      _store.write(_coveredTipKey, _coveredTipShown = true);

  /// Whether the player was asked once if they want a daily reminder.
  bool _reminderOffered;
  bool get reminderOffered => _reminderOffered;
  void markReminderOffer() =>
      _store.write(_reminderOfferKey, _reminderOffered = true);

  /// The first level after which the player may be asked for a rating.
  static const reviewLevel = 15;

  /// Whether to ask for a rating after winning [level]. Only once ever.
  bool _reviewAsked;
  bool mayAskReview(int level) => level >= reviewLevel && !_reviewAsked;
  void markReview() => _store.write(_reviewKey, _reviewAsked = true);

  /// The level to play next.
  int get level => _level;

  Set<Motif> get unlocked => unlockedMotifs(_level);

  /// Moves on after [level] is won.
  void completeLevel(int level) {
    _store.write(_levelGameKey, null);
    if (level != _level) return;
    _level++;
    _store.write(_levelKey, _level);
    notifyListeners();
  }

  /// Jumps to any level. Only for trying levels out during development.
  void jumpTo(int level) {
    _store.write(_levelGameKey, null);
    _store.write(_levelKey, _level = level);
    notifyListeners();
  }

  /// The daily puzzle is too hard for someone's very first game.
  bool get isDailyOpen => _level >= dailyUnlockLevel;

  bool isDailyDone(DateTime today) => _lastDaily == dailySeed(today);

  /// Days in a row with a finished daily puzzle. Today still counts as open,
  /// so the streak only breaks when a whole day was missed.
  int dailyStreak(DateTime today) =>
      isDailyDone(today) || _lastDaily == dailySeed(_dayBefore(today))
      ? _dailyStreak
      : 0;

  void completeDaily(DateTime day) {
    _store.write(_dailyGameKey, null);
    if (isDailyDone(day)) return;
    _dailyStreak = dailyStreak(day) + 1;
    _lastDaily = dailySeed(day);
    _store.write(_streakKey, _dailyStreak);
    _store.write(_lastDailyKey, _lastDaily);
    notifyListeners();
  }

  void saveLevelGame(int level, GameState state) =>
      _save(_levelGameKey, level, state);

  void saveDailyGame(DateTime day, GameState state) =>
      _save(_dailyGameKey, dailySeed(day), state);

  /// The unfinished game of [level], if there is one.
  GameState? savedLevelGame(int level) => _load(_levelGameKey, level);

  /// The unfinished puzzle of [day]. Puzzles of earlier days are dropped.
  GameState? savedDailyGame(DateTime day) =>
      _load(_dailyGameKey, dailySeed(day));

  void _save(String key, int number, GameState state) =>
      _store.write(key, {'number': number, 'state': state.toJson()});

  GameState? _load(String key, int number) => _store.readObject(
    key,
    (json) => json['number'] == number
        ? GameState.fromJson(json['state'] as Map<String, dynamic>)
        : null,
  );

  static DateTime _dayBefore(DateTime day) =>
      DateTime(day.year, day.month, day.day - 1);
}

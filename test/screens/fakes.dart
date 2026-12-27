import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tulipa/app/app.dart';
import 'package:tulipa/app/progress.dart';
import 'package:tulipa/app/services.dart';
import 'package:tulipa/app/settings.dart';
import 'package:tulipa/app/store.dart';
import 'package:tulipa/game/game_state.dart';
import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/game/level_pack.dart';
import 'package:tulipa/services/ads.dart';
import 'package:tulipa/services/analytics.dart';
import 'package:tulipa/services/feedback.dart';
import 'package:tulipa/services/reminders.dart';

class FakeAds extends Ads {
  RewardedStatus status = RewardedStatus.ready;
  bool earns = true;
  bool started = false;
  int rewardedShown = 0;
  final interstitialsAfter = <int>[];

  /// When set, an interstitial stays open until this completes.
  Completer<void>? openInterstitial;

  @override
  RewardedStatus get rewardedStatus => status;

  void change(RewardedStatus next) {
    status = next;
    notifyListeners();
  }

  @override
  Future<void> start() async => started = true;

  @override
  Future<bool> showRewarded() async {
    rewardedShown++;
    return earns;
  }

  @override
  Future<void> showInterstitialAfter(int level) async {
    interstitialsAfter.add(level);
    await openInterstitial?.future;
  }

  @override
  Future<bool> showPrivacyOptions() async => false;
}

class FakeFeedback implements GameFeedback {
  final events = <GameEvent>[];

  @override
  void play(GameEvent event) => events.add(event);

  @override
  void setAdVisible(bool visible) {}
}

class FakeReminders implements Reminders {
  bool allowed = true;
  ReminderText? scheduled;

  @override
  Future<bool> askPermission() async => allowed;

  @override
  Future<void> schedule(ReminderText text, {required bool skipToday}) async =>
      scheduled = text;

  @override
  Future<void> cancel() async => scheduled = null;
}

/// The whole app on a fake phone.
class TestPhone {
  TestPhone._(this.tester, this.store);

  final WidgetTester tester;
  final Store store;
  final ads = FakeAds();
  final feedback = FakeFeedback();
  final reminders = FakeReminders();
  late final progress = Progress(store);
  late final settings = Settings(store);
  DateTime now = DateTime(2027, 1, 5, 12);

  static Future<TestPhone> start(
    WidgetTester tester, {
    int level = 1,
    String language = 'tr',
    Size size = const Size(393, 852),
    double textScale = 1,
    bool hasFreeHint = false,
    Map<String, Object> saved = const {},
  }) async {
    SharedPreferences.setMockInitialValues({
      'level': level,
      'language': language,
      'freeHintUsed': !hasFreeHint,
      ...saved,
    });
    tester.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final phone = TestPhone._(tester, await Store.open());
    await tester.pumpWidget(
      Services(
        progress: phone.progress,
        settings: phone.settings,
        levels: LevelPack(const []),
        ads: phone.ads,
        feedback: phone.feedback,
        reminders: phone.reminders,
        analytics: const LocalAnalytics(),
        clock: () => phone.now,
        child: const RepaintBoundary(child: TulipaApp()),
      ),
    );
    await phone.wait();
    return phone;
  }

  /// Not `pumpAndSettle`: a glowing tile never settles.
  Future<void> wait([int milliseconds = 600]) async {
    await tester.pump();
    for (var i = 0; i < milliseconds; i += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(String text) async {
    await tester.tap(find.text(text));
    await wait();
  }

  Future<void> tapTile(int id) async {
    await tester.tap(find.byKey(ValueKey('tile-$id')));
    await wait(50);
  }

  /// Plays tiles [from] up to [to] in the order that wins.
  Future<void> playTiles(int from, int to) async {
    for (var id = from; id < to; id++) {
      await tapTile(id);
    }
  }
}

/// Picks tiles of different motifs until [count] of them are in the tray.
GameState _pileUp(int level, int count) {
  GameState? search(GameState state) {
    if (state.tray.length == count) return state;
    final motifs = {for (final tile in state.tray) tile.motif};
    for (final tile in state.pickableTiles) {
      if (motifs.contains(tile.motif)) continue;
      if (search(state.pick(tile.id)) case final found?) return found;
    }
    return null;
  }

  return search(GameState.start(generateLevel(level)))!;
}

String _save(int level, GameState state) =>
    jsonEncode({'number': level, 'state': state.toJson()});

String saveWithSixMotifs(int level) => _save(level, _pileUp(level, 6));

String lostSave(int level) => _save(level, _pileUp(level, 7));

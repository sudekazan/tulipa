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
import 'package:tulipa/services/reviews.dart';
import 'package:tulipa/services/support.dart';
import 'package:tulipa/widgets/celebration.dart';

class FakeAds extends Ads {
  RewardedStatus status = RewardedStatus.ready;
  bool earns = true;
  bool started = false;
  int rewardedShown = 0;
  final interstitialsAfter = <int>[];

  /// When set, an interstitial stays open until this completes.
  Completer<void>? openInterstitial;

  /// Whether there is an interstitial to show.
  bool hasInterstitial = true;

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
  Future<bool> showInterstitialAfter(int level) async {
    interstitialsAfter.add(level);
    await openInterstitial?.future;
    return hasInterstitial;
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

class FakeAnalytics implements Analytics {
  final events = <String>[];

  @override
  void log(String event, [Map<String, Object> details = const {}]) =>
      events.add(event);
}

class FakeReviews implements Reviews {
  int asked = 0;

  @override
  Future<void> ask() async => asked++;
}

class FakeSupport implements Support {
  bool opens = true;
  int opened = 0;

  @override
  Future<bool> open() async {
    opened++;
    return opens;
  }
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
  final analytics = FakeAnalytics();
  final reviews = FakeReviews();
  final support = FakeSupport();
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
        analytics: phone.analytics,
        reviews: phone.reviews,
        support: phone.support,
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

  /// Plays all of [level] and waits for the way on.
  Future<void> winLevel(int level) async {
    await playTiles(0, generateLevel(level).length);
    await wait(Celebration.duration.inMilliseconds + 1500);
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

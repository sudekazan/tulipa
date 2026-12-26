import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tulipa/app/game_controller.dart';
import 'package:tulipa/app/progress.dart';
import 'package:tulipa/app/settings.dart';
import 'package:tulipa/app/store.dart';
import 'package:tulipa/game/game_state.dart';
import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/game/level_pack.dart';
import 'package:tulipa/services/ad_policy.dart';

import '../game/helpers.dart';

void main() {
  late Store store;
  final pack = LevelPack(const []);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await Store.open();
  });

  /// What a new start of the app would read.
  Progress reopened() => Progress(store);

  test('oyun durumu kaydedilip aynen geri okunur', () {
    var state = lostGame().continueGame();
    state = state.pick(15).pick(1);
    final copy = GameState.fromJson(state.toJson());
    expect(copy.toJson(), state.toJson());
    expect(idsOf(copy.undo().undo().hold), idsOf(state.undo().undo().hold));
  });

  group('Yarım kalan oyun', () {
    test('uygulama kapanıp açılınca kaldığı yerden sürer', () {
      final game = GameController.level(Progress(store), pack, 1)
        ..pick(0)
        ..pick(1);
      final again = GameController.level(reopened(), pack, 1);
      expect(idsOf(again.state.tray), idsOf(game.state.tray));
      expect(again.state.canUndo, isTrue);
    });

    test('bölüm kazanılınca silinir ve sıradaki bölüme geçilir', () {
      final progress = Progress(store);
      final game = GameController.level(progress, pack, 1);
      for (final tile in generateLevel(1)) {
        game.pick(tile.id);
      }
      expect(game.state.status, GameStatus.won);
      expect(progress.level, 2);
      expect(reopened().level, 2);
      expect(reopened().savedLevelGame(1), isNull);
    });

    test('dünkü günlük bulmaca bugüne taşınmaz', () {
      final today = DateTime(2027, 3, 1);
      GameController.daily(Progress(store), today).pick(0);
      expect(reopened().savedDailyGame(today), isNotNull);
      expect(reopened().savedDailyGame(DateTime(2027, 3, 2)), isNull);
    });

    test('bozuk kayıt oyunu engellemez', () async {
      await store.write('game.level', '{"number":1,"state":{"board":7}}');
      expect(reopened().savedLevelGame(1), isNull);
      await store.write('game.level', 'xx');
      expect(reopened().savedLevelGame(1), isNull);
    });
  });

  group('Günlük seri', () {
    test('art arda günlerde artar, gün kaçınca sıfırlanır', () {
      final progress = Progress(store);
      expect(progress.dailyStreak(DateTime(2027, 2, 27)), 0);
      progress.completeDaily(DateTime(2027, 2, 27, 23));
      progress.completeDaily(DateTime(2027, 2, 28, 1));
      progress.completeDaily(DateTime(2027, 2, 28, 5));
      expect(progress.dailyStreak(DateTime(2027, 2, 28)), 2);
      // A month boundary, and today is still open.
      expect(reopened().dailyStreak(DateTime(2027, 3, 1)), 2);
      expect(reopened().isDailyDone(DateTime(2027, 3, 1)), isFalse);
      expect(progress.dailyStreak(DateTime(2027, 3, 2)), 0);
      progress.completeDaily(DateTime(2027, 3, 2));
      expect(progress.dailyStreak(DateTime(2027, 3, 2)), 1);
    });
  });

  group('İlk bölüm alıştırması', () {
    test('ilk üçlü silinene kadar parlar', () {
      final game = GameController.level(Progress(store), pack, 1);
      expect(game.glowingTileIds, {0, 1, 2});
      game.pick(0);
      expect(game.glowingTileIds, {0, 1, 2});
      game
        ..pick(1)
        ..pick(2);
      expect(game.glowingTileIds, isEmpty);
    });

    test('başka bölümde olmaz', () {
      final game = GameController.level(Progress(store), pack, 2);
      expect(game.glowingTileIds, isEmpty);
    });
  });

  group('Yardımcılar', () {
    test('ipucu bir taşı parlatır, hamleyle söner', () {
      final game = GameController.level(Progress(store), pack, 12);
      expect(game.checkHint(), HintCheck.available);
      game.showHint();
      expect(game.glowingTileIds, hasLength(1));
      game.pick(game.glowingTileIds.single);
      expect(game.glowingTileIds, isEmpty);
    });

    test('baştan başla bölümü ilk haline getirir', () {
      final game = GameController.level(Progress(store), pack, 12);
      final before = game.state.toJson();
      game
        ..pick(0)
        ..shuffle()
        ..undo()
        ..restart();
      expect(game.state.toJson(), before);
    });
  });

  group('Geçiş reklamı kuralı', () {
    late DateTime now;
    late AdPolicy policy;
    setUp(() {
      now = DateTime(2027, 1, 1, 12);
      policy = AdPolicy(store, clock: () => now);
    });

    test('ilk 5 bölümde yok', () {
      for (var level = 1; level <= 5; level++) {
        expect(policy.mayShowInterstitial(level), isFalse);
      }
      expect(policy.mayShowInterstitial(6), isTrue);
    });

    test('her reklamdan sonra en az 3 dakika beklenir', () {
      policy.adShown();
      now = now.add(const Duration(minutes: 2, seconds: 59));
      expect(policy.mayShowInterstitial(9), isFalse);
      now = now.add(const Duration(seconds: 1));
      expect(policy.mayShowInterstitial(9), isTrue);
    });

    test('uygulama yeniden açılınca bekleme unutulmaz', () {
      policy.adShown();
      final reopened = AdPolicy(store, clock: () => now);
      expect(reopened.mayShowInterstitial(9), isFalse);
    });
  });

  test('ayarlar saklanır, bildirim kapalı başlar', () {
    final settings = Settings(store);
    expect(settings.reminder, isFalse);
    expect(settings.music, isTrue);
    settings
      ..music = false
      ..languageCode = 'tr';
    expect(Settings(store).music, isFalse);
    expect(Settings(store).languageCode, 'tr');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/game/game_state.dart';
import 'package:tulipa/game/motif.dart';
import 'package:tulipa/game/tile.dart';

import 'helpers.dart';

const a = Motif.tulip;
const b = Motif.pomegranate;
const c = Motif.eye;

void main() {
  group('Kapalı taş', () {
    Tile at(int id, int layer, int x, int y) =>
        Tile(id: id, layer: layer, x: x, y: y, motif: a);

    bool bottomOpenUnder(int layer, int x, int y) {
      final state = GameState.start([
        at(0, 0, 10, 10),
        at(1, layer, x, y),
        at(2, 0, 100, 100),
      ]);
      return state.canPick(0);
    }

    test('üstünde yarım taş bile binen taş varsa kapalıdır', () {
      expect(bottomOpenUnder(1, 10, 10), isFalse);
      expect(bottomOpenUnder(1, 11, 11), isFalse);
      expect(bottomOpenUnder(1, 9, 11), isFalse);
    });

    test('yatayda ya da dikeyde 2 birim uzaktaki taş kapatmaz', () {
      expect(bottomOpenUnder(1, 12, 10), isTrue);
      expect(bottomOpenUnder(1, 10, 8), isTrue);
      expect(bottomOpenUnder(1, 12, 12), isTrue);
      expect(bottomOpenUnder(1, 11, 12), isTrue);
    });

    test('arada boş katman olsa da üstteki taş kapatır', () {
      expect(bottomOpenUnder(4, 11, 10), isFalse);
    });

    test('alttaki taş üsttekini kapatmaz', () {
      final state = GameState.start([
        at(0, 0, 0, 0),
        at(1, 1, 0, 0),
        at(2, 0, 50, 0),
      ]);
      expect(state.canPick(1), isTrue);
    });

    test('kapalı taş seçilemez, üstü kalkınca açılır', () {
      final state = GameState.start(stackedTiles([a, a, a]));
      expect(() => state.pick(1), throwsStateError);
      expect(state.pick(0).canPick(1), isTrue);
      expect(state.pick(0).canPick(2), isFalse);
    });
  });

  group('Çubuğa ekleme', () {
    test('yeni motif sona, aynı motif kendi yanına girer', () {
      final start = GameState.start(flatTiles([a, b, c, a, a, b, b, c, c]));
      final state = pickAll(start, [0, 1, 2, 3]);
      expect(idsOf(state.tray), [0, 3, 1, 2]);
    });

    test('üçüncü aynı taş gelince üçü silinir, kalanların sırası korunur', () {
      final start = GameState.start(flatTiles([a, b, c, a, a, b, b, c, c]));
      final state = pickAll(start, [0, 1, 2, 3, 4]);
      expect(idsOf(state.tray), [1, 2]);
      expect(idsOf(state.board), [5, 6, 7, 8]);
    });

    test('pick eski durumu değiştirmez', () {
      final start = GameState.start(flatTiles([a, a, a]));
      start.pick(0);
      expect(start.tray, isEmpty);
      expect(start.board, hasLength(3));
    });
  });

  group('Kazanma ve kaybetme', () {
    test('bütün taşlar silinince kazanılır', () {
      final start = GameState.start(flatTiles([a, a, a]));
      expect(pickAll(start, [0, 1]).status, GameStatus.playing);
      expect(pickAll(start, [0, 1, 2]).status, GameStatus.won);
    });

    test('silmeden sonra 7 taş kalırsa kaybedilir', () {
      final state = lostGame();
      expect(state.tray, hasLength(7));
      expect(state.status, GameStatus.lost);
      expect(state.canPick(1), isFalse);
      expect(() => state.pick(1), throwsStateError);
    });

    test('6 taş varken yedinci taş üçlü yaparsa oyun sürer', () {
      final start = GameState.start(sevenMotifTiles);
      final state = pickAll(start, [0, 1, 3, 6, 9, 12, 2]);
      expect(state.status, GameStatus.playing);
      expect(idsOf(state.tray), [3, 6, 9, 12]);
    });
  });

  group('Geri al', () {
    test('son taşı eski yerine döndürür ve bir hak harcar', () {
      final start = GameState.start(flatTiles([a, b, a, a, b, b]));
      final state = pickAll(start, [0, 1, 2]).undo();
      expect(idsOf(state.tray), [0, 1]);
      expect(idsOf(state.board), [2, 3, 4, 5]);
      expect(state.undosLeft, 2);
    });

    test('bölüm başına 3 kez çalışır', () {
      var state = GameState.start(flatTiles([a, b, a, a, b, b]));
      expect(state.canUndo, isFalse);
      expect(state.undo, throwsStateError);
      for (var i = 0; i < 3; i++) {
        state = state.pick(0).undo();
      }
      expect(state.undosLeft, 0);
      expect(state.pick(0).canUndo, isFalse);
    });

    test('üst üste geri alınabilir', () {
      final start = GameState.start(stackedTiles([a, b, c, a, b, c, a, b, c]));
      final state = pickAll(start, [0, 1, 2]).undo().undo().undo();
      expect(state.tray, isEmpty);
      expect(idsOf(state.board), idsOf(start.board));
    });

    test('üçlü silinince pasif kalır, yeni taşla açılır, hak harcanmaz', () {
      final start = GameState.start(flatTiles([a, a, a, b, b, b]));
      final cleared = pickAll(start, [3, 0, 1, 2]);
      expect(cleared.canUndo, isFalse);
      expect(cleared.undosLeft, 3);

      final next = cleared.pick(4);
      expect(next.canUndo, isTrue);
      expect(idsOf(next.undo().tray), [3]);
      expect(next.undo().canUndo, isFalse);
    });

    test('kaybedildikten sonra çalışmaz', () {
      expect(lostGame().canUndo, isFalse);
      expect(lostGame().undo, throwsStateError);
    });

    test('devam ettikten sonra yeni taş alınana kadar pasiftir', () {
      final state = lostGame().continueGame();
      expect(state.canUndo, isFalse);
      expect(state.undosLeft, 3);
      expect(state.pick(1).canUndo, isTrue);
    });

    test('bekleme alanından alınan taş oraya, aynı sıraya döner', () {
      final state = lostGame().continueGame();
      final undone = state.pick(15).undo();
      expect(idsOf(undone.hold), idsOf(state.hold));
      expect(idsOf(undone.tray), idsOf(state.tray));
      expect(idsOf(undone.board), idsOf(state.board));
    });
  });

  group('Devam et', () {
    test('çubuğun son 3 taşını bekleme alanına alır, oyun sürer', () {
      final state = lostGame().continueGame();
      expect(idsOf(state.tray), [0, 3, 6, 9]);
      expect(idsOf(state.hold), [12, 15, 18]);
      expect(state.status, GameStatus.playing);
    });

    test('bekleyen taşların hepsi çubuğa alınabilir ve eşleşir', () {
      final state = pickAll(lostGame().continueGame(), [13, 14, 12]);
      expect(idsOf(state.tray), [0, 3, 6, 9]);
      expect(idsOf(state.hold), [15, 18]);
    });

    test('yalnızca kaybedince ve bölüm başına 1 kez kullanılır', () {
      expect(GameState.start(sevenMotifTiles).canContinue, isFalse);
      final state = lostGame().continueGame();
      final lostAgain = pickAll(state, [12, 15, 18]);
      expect(lostAgain.status, GameStatus.lost);
      expect(lostAgain.canContinue, isFalse);
      expect(lostAgain.continueGame, throwsStateError);
    });

    test('bekleme alanı boşalmadan bölüm kazanılmaz', () {
      var state = lostGame().continueGame();
      state = pickAll(state, [1, 2, 4, 5, 7, 8, 10, 11]);
      state = pickAll(state, [13, 14, 16, 17, 19, 20]);
      expect(state.board, isEmpty);
      expect(state.status, GameStatus.playing);
      expect(pickAll(state, [12, 15, 18]).status, GameStatus.won);
    });
  });

  group('Geçersiz bölüm', () {
    test(
      'boş, üçe bölünmeyen, çakışan ya da aynı kimlikli taşlar reddedilir',
      () {
        expect(() => GameState.start([]), throwsArgumentError);
        expect(() => GameState.start(flatTiles([a, a])), throwsArgumentError);
        expect(
          () => GameState.start([
            const Tile(id: 0, layer: 0, x: 0, y: 0, motif: a),
            const Tile(id: 1, layer: 0, x: 1, y: 0, motif: a),
            const Tile(id: 2, layer: 0, x: 4, y: 0, motif: a),
          ]),
          throwsArgumentError,
        );
        expect(
          () => GameState.start([
            const Tile(id: 0, layer: 0, x: 0, y: 0, motif: a),
            const Tile(id: 0, layer: 0, x: 2, y: 0, motif: a),
            const Tile(id: 2, layer: 0, x: 4, y: 0, motif: a),
          ]),
          throwsArgumentError,
        );
      },
    );
  });
}

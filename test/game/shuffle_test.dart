import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/game/game_state.dart';
import 'package:tulipa/game/motif.dart';
import 'package:tulipa/game/seeded_random.dart';
import 'package:tulipa/game/shuffle.dart';
import 'package:tulipa/game/solver.dart';
import 'package:tulipa/game/tile.dart';

import 'helpers.dart';

void main() {
  List<Motif> sortedMotifs(Iterable<Tile> tiles) =>
      [for (final t in tiles) t.motif]
        ..sort((x, y) => x.index.compareTo(y.index));

  List<(int, int, int, int)> places(Iterable<Tile> tiles) => [
    for (final t in tiles) (t.id, t.layer, t.x, t.y),
  ];

  List<(int, Motif)> named(Iterable<Tile> tiles) => [
    for (final t in tiles) (t.id, t.motif),
  ];

  group('Karıştır', () {
    test('yalnızca tahtadaki motiflerin yeri değişir', () {
      final state = pickAll(lostGame().continueGame(), [1, 4]);
      final shuffled = shuffleBoard(state, SeededRandom(1));

      expect(places(shuffled.board), places(state.board));
      expect(sortedMotifs(shuffled.board), sortedMotifs(state.board));
      expect(named(shuffled.board), isNot(named(state.board)));
      expect(named(shuffled.tray), named(state.tray));
      expect(named(shuffled.hold), named(state.hold));
      expect(shuffled.undosLeft, state.undosLeft);
      expect(shuffled.canContinue, state.canContinue);
    });

    test('çözülemeyen durumu çözülebilir yapar', () {
      // One pile: after four picks the order below can only be lost.
      final m = Motif.values;
      final state = pickAll(
        GameState.start(
          stackedTiles([
            m[0], m[1], m[2], m[3], m[4], m[5], m[6], //
            m[0], m[1], m[2], m[3], m[4], m[5], m[6],
            m[0], m[1], m[2], m[3], m[4], m[5], m[6],
          ]),
        ),
        [0, 1, 2, 3],
      );
      expect(solve(state).status, SolveStatus.unsolvable);
      for (var seed = 0; seed < 50; seed++) {
        final shuffled = shuffleBoard(state, SeededRandom(seed));
        expect(solve(shuffled).status, SolveStatus.solved, reason: '$seed');
      }
    });

    test('rastgele oynanmış durumlarda sonuç hep çözülebilir', () {
      var checked = 0;
      for (var seed = 0; seed < 200; seed++) {
        final random = SeededRandom(seed);
        var state = GameState.start(_twoLayerBoard);
        for (var i = random.nextInt(12); i > 0; i--) {
          if (state.status == GameStatus.lost && state.canContinue) {
            state = state.continueGame();
          }
          if (state.status != GameStatus.playing) break;
          final open = state.pickableTiles;
          state = state.pick(open[random.nextInt(open.length)].id);
        }
        if (!canShuffle(state)) continue;
        checked++;
        final result = solve(shuffleBoard(state, random));
        expect(result.status, SolveStatus.solved, reason: 'seed $seed');
      }
      expect(checked, greaterThan(100));
    });

    test('sonucu kurtaramayacaksa önceden bildirilir', () {
      final sixSingles = pickAll(GameState.start(sevenMotifTiles), [
        0, 3, 6, 9, 12, 15, //
      ]);
      expect(canShuffle(sixSingles), isFalse);
      expect(() => shuffleBoard(sixSingles, SeededRandom(1)), throwsStateError);
      expect(canShuffle(lostGame()), isFalse);
    });

    test('değişecek motif yoksa yapılamaz', () {
      const a = Motif.tulip;
      expect(canShuffle(GameState.start(flatTiles([a, a, a]))), isFalse);
    });

    test('karıştırmadan sonra geri al, taşı kendi motifiyle döndürür', () {
      final state = pickAll(GameState.start(sevenMotifTiles), [0, 3]);
      final undone = shuffleBoard(state, SeededRandom(3)).undo();
      expect(idsOf(undone.tray), [0]);
      final returned = undone.board.firstWhere((t) => t.id == 3);
      expect(returned.motif, sevenMotifTiles[3].motif);
    });
  });
}

/// 4×4 tiles with a 3×3 layer and two loose tiles on top: 27 tiles, 9 motifs.
final _twoLayerBoard = () {
  final spots = [
    for (var x = 0; x < 4; x++)
      for (var y = 0; y < 4; y++) (0, x * 2, y * 2),
    for (var x = 0; x < 3; x++)
      for (var y = 0; y < 3; y++) (1, x * 2 + 1, y * 2 + 1),
    (2, 2, 2),
    (2, 4, 4),
  ];
  return [
    for (final (i, (layer, x, y)) in spots.indexed)
      Tile(id: i, layer: layer, x: x, y: y, motif: Motif.values[i % 9]),
  ];
}();

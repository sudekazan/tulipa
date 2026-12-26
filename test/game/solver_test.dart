import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/game/game_state.dart';
import 'package:tulipa/game/motif.dart';
import 'package:tulipa/game/seeded_random.dart';
import 'package:tulipa/game/solver.dart';

import 'helpers.dart';

void main() {
  /// Tray holds 6 different motifs, so any open tile loses the game.
  GameState deadEnd() =>
      pickAll(GameState.start(sevenMotifTiles), [0, 3, 6, 9, 12, 15]);

  group('İpucu', () {
    test('gösterilen taşlar izlenince bölüm kazanılır', () {
      var state = pickAll(GameState.start(sevenMotifTiles), [0, 3, 6, 9]);
      while (state.status == GameStatus.playing) {
        final result = solve(state);
        expect(result.status, SolveStatus.solved);
        state = state.pick(result.nextTileId!);
      }
      expect(state.status, GameStatus.won);
    });

    test('çözülemeyen durumda taş göstermez', () {
      final result = solve(deadEnd());
      expect(result.status, SolveStatus.unsolvable);
      expect(result.nextTileId, isNull);
    });

    test('kaybedilmiş oyunda çözüm yoktur', () {
      expect(solve(lostGame()).status, SolveStatus.unsolvable);
    });

    test('bekleme alanındaki taşları da kullanır', () {
      final state = lostGame().continueGame();
      final result = solve(state);
      expect(result.status, SolveStatus.solved);
      expect(pickAll(state, result.tileIds).status, GameStatus.won);
    });

    test('arama sınırı dolunca çözülemez demez, bilinmiyor der', () {
      final state = GameState.start(sevenMotifTiles);
      expect(solve(state, maxSteps: 1).status, SolveStatus.unknown);
    });
  });

  test('küçük tahtalarda her sırayı deneyen aramayla aynı sonucu verir', () {
    final statuses = <SolveStatus>{};
    for (var seed = 0; seed < 150; seed++) {
      final random = SeededRandom(seed);
      final motifs = [
        for (final motif in Motif.values.take(7)) ...[motif, motif, motif],
      ];
      for (var i = motifs.length - 1; i > 0; i--) {
        final j = random.nextInt(i + 1);
        final swapped = motifs[i];
        motifs[i] = motifs[j];
        motifs[j] = swapped;
      }
      // Two piles, so there are few enough orders to try them all.
      final top = stackedTiles(motifs.sublist(0, 11));
      final other = [
        for (final tile in stackedTiles(motifs.sublist(11)))
          tile.copyWith(id: tile.id + 11, x: 10),
      ];
      final state = GameState.start([...top, ...other]);

      final result = solve(state);
      statuses.add(result.status);
      expect(
        result.status == SolveStatus.solved,
        _canWin(state, {}),
        reason: 'seed $seed',
      );
      if (result.status == SolveStatus.solved) {
        expect(pickAll(state, result.tileIds).status, GameStatus.won);
      }
    }
    expect(statuses, {SolveStatus.solved, SolveStatus.unsolvable});
  });
}

/// Plain search that only uses the public game rules.
bool _canWin(GameState state, Set<String> seen) {
  if (state.status != GameStatus.playing) {
    return state.status == GameStatus.won;
  }
  if (!seen.add(idsOf(state.board).join(','))) return false;
  return state.board
      .where((tile) => state.canPick(tile.id))
      .any((tile) => _canWin(state.pick(tile.id), seen));
}

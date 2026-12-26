import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/game/game_state.dart';
import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/game/level_pack.dart';
import 'package:tulipa/game/solver.dart';

import 'helpers.dart';

void main() {
  final pack = LevelPack.decode(
    File('assets/levels/levels.json').readAsStringSync(),
  );

  test('dosyada 100 bölüm var, üreticinin verdiğiyle aynı', () {
    expect(pack.length, 100);
    for (var level = 1; level <= 100; level++) {
      expect(
        pack.tilesFor(level).join('\n'),
        generateLevel(level).join('\n'),
        reason:
            'bölüm $level. Üretici bilerek değiştiyse: '
            'dart run tool/generate_levels.dart',
      );
    }
  });

  test('çözücü 100 bölümün tamamını yardımsız çözer', () {
    for (var level = 1; level <= 100; level++) {
      final state = GameState.start(pack.tilesFor(level));
      final result = solve(state);
      expect(result.status, SolveStatus.solved, reason: 'bölüm $level');
      expect(pickAll(state, result.tileIds).status, GameStatus.won);
    }
  });

  test('100. bölümden sonrasını üretici sürdürür', () {
    expect(pack.tilesFor(101).join('\n'), generateLevel(101).join('\n'));
  });
}

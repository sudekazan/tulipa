import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/game/game_state.dart';
import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/game/level_spec.dart';
import 'package:tulipa/game/motif.dart';
import 'package:tulipa/game/tile.dart';

void main() {
  String describe(List<Tile> tiles) => tiles.join('\n');

  /// Plays the level in id order, which the generator promises to be a win.
  void expectWinnable(List<Tile> tiles, LevelSpec spec, String reason) {
    expect(tiles, hasLength(spec.tileCount), reason: reason);
    expect(
      {for (final tile in tiles) tile.motif},
      hasLength(spec.motifCount),
      reason: reason,
    );
    var state = GameState.start(tiles);
    for (var id = 0; id < tiles.length; id++) {
      state = state.pick(id);
      expect(
        state.tray.length,
        lessThanOrEqualTo(spec.trayLimit),
        reason: '$reason, hamle $id',
      );
    }
    expect(state.status, GameStatus.won, reason: reason);
  }

  test('1-300. bölümler yardımsız kazanılır, çubuk sınırı aşılmaz', () {
    for (var level = 1; level <= 300; level++) {
      expectWinnable(
        generateLevel(level),
        LevelSpec.forLevel(level),
        'bölüm $level',
      );
    }
  });

  test('bölümde yalnızca açılmış motifler çıkar', () {
    for (var level = 1; level <= 100; level++) {
      expect(
        unlockedMotifs(level),
        containsAll({for (final tile in generateLevel(level)) tile.motif}),
      );
    }
  });

  test('yeni açılan motif, açıldığı bölümde mutlaka çıkar', () {
    for (var level = 1; level <= 100; level++) {
      expect(
        {for (final tile in generateLevel(level)) tile.motif},
        containsAll(motifsUnlockedAt(level)),
        reason: 'bölüm $level',
      );
    }
  });

  test('aynı numara aynı bölümü, farklı numara farklı bölümü verir', () {
    expect(describe(generateLevel(42)), describe(generateLevel(42)));
    final all = {for (var n = 1; n <= 200; n++) describe(generateLevel(n))};
    expect(all, hasLength(200));
  });

  // After release these numbers must stay the same. If they change, players
  // get other levels after an update than before it.
  test('üretilen bölümler ve günlük bulmacalar sürümler arasında değişmez', () {
    expect(
      _fingerprint([for (var n = 101; n <= 200; n++) generateLevel(n)]),
      3940241737,
    );
    expect(
      _fingerprint([
        for (var i = 0; i < 100; i++) generateDaily(DateTime(2027, 1, 1 + i)),
      ]),
      1463687533,
    );
  });

  test('ilk bölüm açıkta duran bir üçlüyle başlar', () {
    final tiles = generateLevel(1);
    final state = GameState.start(tiles);
    expect({for (final t in tiles.take(3)) t.motif}, hasLength(1));
    expect(tiles.take(3).every((t) => state.canPick(t.id)), isTrue);
  });

  group('Günlük bulmaca', () {
    test('saat fark etmez, gün değişince bulmaca değişir', () {
      final morning = generateDaily(DateTime(2027, 1, 5, 6));
      final night = generateDaily(DateTime(2027, 1, 5, 23, 59));
      final nextDay = generateDaily(DateTime(2027, 1, 6));
      expect(describe(morning), describe(night));
      expect(describe(morning), isNot(describe(nextDay)));
    });

    test('iki yıl boyunca her gün orta zorlukta ve kazanılabilir', () {
      final motifs = <Motif>{};
      for (var i = 0; i < 730; i++) {
        final date = DateTime(2027, 1, 1 + i);
        final spec = LevelSpec.forDaily(date);
        expect(spec.layers, 3);
        expect(spec.tileCount, inInclusiveRange(36, 54));
        expect(spec.motifCount, inInclusiveRange(8, 10));
        final tiles = generateDaily(date);
        expectWinnable(tiles, spec, '$date');
        motifs.addAll([for (final tile in tiles) tile.motif]);
      }
      expect(motifs, unlockedMotifs(dailyUnlockLevel));
    });
  });
}

/// A short number that changes when any tile changes (32-bit FNV-1a).
int _fingerprint(List<List<Tile>> levels) {
  var hash = 0x811C9DC5;
  for (final unit in levels.expand((l) => l).join().codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

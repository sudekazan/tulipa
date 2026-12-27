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

  test('birbirine benzeyen yıldız ile penç aynı bölümde çıkmaz', () {
    const lookalikes = {Motif.seljukStar, Motif.rosette};
    final seen = <Motif>{};
    for (var level = 1; level <= 300; level++) {
      final motifs = {for (final tile in generateLevel(level)) tile.motif};
      expect(motifs.containsAll(lookalikes), isFalse, reason: 'bölüm $level');
      seen.addAll(motifs);
    }
    expect(seen, Motif.values.toSet());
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
      4091922553,
    );
    expect(
      _fingerprint([
        for (var i = 0; i < 100; i++) generateDaily(DateTime(2027, 1, 1 + i)),
      ]),
      1463687533,
    );
  });

  test('100. bölümden sonra eş taşlar daha çok gizlenir', () {
    // How often a match was already open when the copy before it was picked.
    double openMatches(int from, int to) {
      var open = 0;
      var all = 0;
      for (var level = from; level <= to; level++) {
        var state = GameState.start(generateLevel(level));
        final last = <Motif, Set<int>>{};
        for (var id = 0; state.status == GameStatus.playing; id++) {
          final motif = state.board.firstWhere((t) => t.id == id).motif;
          if (state.tray.any((t) => t.motif == motif)) {
            all++;
            if (last[motif]!.contains(id)) open++;
          }
          last[motif] = {for (final t in state.pickableTiles) t.id};
          state = state.pick(id);
        }
      }
      return open / all;
    }

    final before = openMatches(91, 100);
    final start = openMatches(101, 110);
    final top = openMatches(161, 170);
    expect(start, lessThan(before));
    expect(top, lessThan(start));
    expect(top, lessThan(before / 2));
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

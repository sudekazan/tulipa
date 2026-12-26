import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/game/level_spec.dart';
import 'package:tulipa/game/motif.dart';

void main() {
  void expectRange(
    int from,
    int to, {
    required (int, int) motifs,
    required int layers,
    required (int, int) tiles,
  }) {
    for (var level = from; level <= to; level++) {
      final spec = LevelSpec.forLevel(level);
      final reason = 'bölüm $level';
      expect(
        spec.motifCount,
        inInclusiveRange(motifs.$1, motifs.$2),
        reason: reason,
      );
      expect(spec.layers, layers, reason: reason);
      expect(
        spec.tileCount,
        inInclusiveRange(tiles.$1, tiles.$2),
        reason: reason,
      );
      expect(spec.tileCount % 3, 0, reason: reason);
      expect(spec.motifPool, hasLength(greaterThanOrEqualTo(spec.motifCount)));
    }
    expect(LevelSpec.forLevel(from).tileCount, tiles.$1);
    expect(LevelSpec.forLevel(to).tileCount, tiles.$2);
  }

  test('ilk 100 bölüm zorluk tablosuna uyar', () {
    expectRange(1, 5, motifs: (6, 6), layers: 2, tiles: (18, 27));
    expectRange(6, 30, motifs: (8, 10), layers: 3, tiles: (36, 54));
    expectRange(31, 70, motifs: (10, 13), layers: 4, tiles: (60, 84));
    expectRange(71, 100, motifs: (13, 16), layers: 5, tiles: (90, 120));
  });

  test('çubuk sınırı kolayda 4, zorda 6', () {
    expect(LevelSpec.forLevel(1).trayLimit, 4);
    expect(LevelSpec.forLevel(30).trayLimit, 4);
    expect(LevelSpec.forLevel(50).trayLimit, 5);
    expect(LevelSpec.forLevel(100).trayLimit, 6);
  });

  test('motifler belgedeki bölümlerde açılır', () {
    expect(unlockedMotifs(1), {
      Motif.tulip, Motif.seljukStar, Motif.pomegranate, //
      Motif.ramsHorn, Motif.eye, Motif.runningWater,
    });
    expect(unlockedMotifs(5), hasLength(6));
    const later = {
      6: [Motif.carnation, Motif.cintamani],
      16: [Motif.handsOnHips],
      24: [Motif.cypress],
      31: [Motif.rosette],
      40: [Motif.treeOfLife],
      55: [Motif.bird],
      71: [Motif.amulet],
      80: [Motif.sazLeaf],
      90: [Motif.burr],
    };
    later.forEach((level, motifs) {
      expect(motifsUnlockedAt(level), motifs);
      expect(unlockedMotifs(level - 1), isNot(contains(motifs.first)));
      expect(unlockedMotifs(level), containsAll(motifs));
    });
    expect(motifsUnlockedAt(7), isEmpty);
    expect(unlockedMotifs(100), Motif.values.toSet());
  });

  test('yeni açılan motif o bölümde mutlaka çıkar', () {
    for (var level = 1; level <= 100; level++) {
      final spec = LevelSpec.forLevel(level);
      expect(spec.motifCount, unlockedMotifs(level).length);
    }
  });

  test('100. bölümden sonra her 10 bölümde 60 taştan 120 taşa tırmanır', () {
    for (final start in [101, 111, 991]) {
      final counts = [
        for (var i = 0; i < 10; i++) LevelSpec.forLevel(start + i).tileCount,
      ];
      expect(counts.first, 60);
      expect(counts.last, 120);
      expect(counts, [...counts]..sort());
      expect(LevelSpec.forLevel(start).layers, 4);
      expect(LevelSpec.forLevel(start + 9).layers, 5);
      expect(LevelSpec.forLevel(start).trayLimit, 5);
      expect(LevelSpec.forLevel(start + 9).trayLimit, 6);
    }
  });

  test('geçersiz bölüm numarası reddedilir', () {
    expect(() => LevelSpec.forLevel(0), throwsRangeError);
  });
}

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
    expectRange(6, 30, motifs: (9, 10), layers: 3, tiles: (36, 54));
    expectRange(31, 70, motifs: (9, 10), layers: 4, tiles: (54, 72));
    expectRange(71, 100, motifs: (10, 11), layers: 4, tiles: (75, 96));
  });

  test('çubuk sınırı kolayda 4, zorda 5', () {
    expect(LevelSpec.forLevel(1).trayLimit, 4);
    expect(LevelSpec.forLevel(30).trayLimit, 4);
    expect(LevelSpec.forLevel(70).trayLimit, 4);
    expect(LevelSpec.forLevel(100).trayLimit, 5);
  });

  test('motifler belgedeki bölümlerde açılır', () {
    expect(unlockedMotifs(1), {
      Motif.tulip, Motif.seljukStar, Motif.pomegranate, //
      Motif.ramsHorn, Motif.eye, Motif.runningWater,
    });
    expect(unlockedMotifs(5), hasLength(6));
    const later = {
      6: [
        Motif.carnation, Motif.cintamani, //
        Motif.handsOnHips, Motif.cypress,
      ],
      16: [Motif.rosette, Motif.treeOfLife],
      24: [Motif.bird],
      31: [Motif.amulet],
      40: [Motif.sazLeaf],
      55: [Motif.burr],
    };
    later.forEach((level, motifs) {
      expect(motifsUnlockedAt(level), motifs);
      expect(unlockedMotifs(level - 1), isNot(contains(motifs.first)));
      expect(unlockedMotifs(level), containsAll(motifs));
    });
    expect(motifsUnlockedAt(7), isEmpty);
    expect(unlockedMotifs(100), Motif.values.toSet());
  });

  test('sıradaki motifin açılacağı bölüm bilinir', () {
    expect(nextUnlockAfter(1), 6);
    expect(nextUnlockAfter(6), 16);
    expect(nextUnlockAfter(54), 55);
    expect(nextUnlockAfter(55), isNull);
    expect(lastUnlockAt(5), 1);
    expect(lastUnlockAt(6), 6);
  });

  test('günlük bulmaca yalnızca açıldığı günkü motifleri kullanır', () {
    expect(
      LevelSpec.forDaily(DateTime(2027, 1, 5)).motifPool,
      unlockedMotifs(dailyUnlockLevel),
    );
  });

  test('100. bölümden sonra her 10 bölümde 60 taştan 96 taşa tırmanır', () {
    for (final start in [101, 111, 991]) {
      final specs = [
        for (var i = 0; i < 10; i++) LevelSpec.forLevel(start + i),
      ];
      final counts = [for (final spec in specs) spec.tileCount];
      expect(counts.first, 60);
      expect(counts.last, 96);
      expect(counts, [...counts]..sort());
      expect({for (final spec in specs) spec.layers}, {4});
      expect(specs.first.trayLimit, 4);
      expect(specs.last.trayLimit, 5);
    }
  });

  test('100. bölümden sonra zorluk kademeli artar, 161de tavana ulaşır', () {
    for (var level = 1; level <= 100; level++) {
      expect(LevelSpec.forLevel(level).hideMatches, 0, reason: 'bölüm $level');
    }
    expect(LevelSpec.forDaily(DateTime(2027, 1, 5)).hideMatches, 0);

    final ends = [for (var n = 110; n <= 200; n += 10) LevelSpec.forLevel(n)];
    expect(
      [for (final spec in ends) spec.hideMatches],
      [40, 50, 60, 70, 80, 90, 100, 100, 100, 100],
    );
    expect(
      [for (final spec in ends) spec.motifCount],
      [11, 11, 12, 12, 13, 13, 14, 14, 14, 14],
    );
  });

  test('zor bölümler 20den 100e kadar her 10 bölümde bir gelir', () {
    expect(
      [
        for (var level = 1; level <= 200; level++)
          if (isHardLevel(level)) level,
      ],
      [20, 30, 40, 50, 60, 70, 80, 90, 100],
    );
  });

  test('geçersiz bölüm numarası reddedilir', () {
    expect(() => LevelSpec.forLevel(0), throwsRangeError);
  });
}

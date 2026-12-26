import 'motif.dart';
import 'seeded_random.dart';

/// The level at which each motif first appears.
const _unlockLevels = <int, List<Motif>>{
  1: [
    Motif.tulip,
    Motif.seljukStar,
    Motif.pomegranate,
    Motif.ramsHorn,
    Motif.eye,
    Motif.runningWater,
  ],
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

/// Motifs that are new in [level]. Empty for most levels.
List<Motif> motifsUnlockedAt(int level) => _unlockLevels[level] ?? const [];

extension MotifUnlock on Motif {
  /// The first level this motif appears in.
  int get unlockLevel =>
      _unlockLevels.entries.firstWhere((e) => e.value.contains(this)).key;
}

/// Every motif the player knows in [level].
Set<Motif> unlockedMotifs(int level) => {
  for (final entry in _unlockLevels.entries)
    if (entry.key <= level) ...entry.value,
};

/// How hard a level is.
class LevelSpec {
  const LevelSpec({
    required this.tileCount,
    required this.layers,
    required this.motifCount,
    required this.motifPool,
    required this.trayLimit,
  });

  factory LevelSpec.forLevel(int level) {
    RangeError.checkNotNegative(level - 1, 'level');
    return switch (level) {
      <= 5 => _unlocked(level, 1, 5, tiles: (18, 27), layers: 2, trayLimit: 4),
      <= 30 => _unlocked(
        level,
        6,
        30,
        tiles: (36, 54),
        layers: 3,
        trayLimit: 4,
      ),
      <= 70 => _unlocked(
        level,
        31,
        70,
        tiles: (60, 84),
        layers: 4,
        trayLimit: 5,
      ),
      <= 100 => _unlocked(
        level,
        71,
        100,
        tiles: (90, 120),
        layers: 5,
        trayLimit: 6,
      ),
      _ => _wave((level - 1) % _waveLength),
    };
  }

  /// The daily puzzle is always as hard as levels 6–30, with any motifs.
  factory LevelSpec.forDaily(DateTime date) {
    final random = SeededRandom(dailySeed(date) ^ 0x5EED);
    return LevelSpec(
      tileCount: 36 + 3 * random.nextInt(7),
      layers: 3,
      motifCount: 8 + random.nextInt(3),
      motifPool: Motif.values,
      trayLimit: 4,
    );
  }

  static const _waveLength = 10;

  final int tileCount;
  final int layers;
  final int motifCount;

  /// The motifs to choose [motifCount] from.
  final List<Motif> motifPool;

  /// The most tiles that pile up in the tray when the level is played in the
  /// order it was made in.
  final int trayLimit;

  static LevelSpec _unlocked(
    int level,
    int first,
    int last, {
    required (int, int) tiles,
    required int layers,
    required int trayLimit,
  }) {
    final motifs = unlockedMotifs(level).toList();
    return LevelSpec(
      tileCount:
          3 *
          _between(tiles.$1 ~/ 3, tiles.$2 ~/ 3, level - first, last - first),
      layers: layers,
      motifCount: motifs.length,
      motifPool: motifs,
      trayLimit: trayLimit,
    );
  }

  /// After level 100 every ten levels climb from 60 tiles to 120.
  static LevelSpec _wave(int step) {
    final tileCount = 3 * _between(20, 40, step, _waveLength - 1);
    final isHard = tileCount >= 90;
    return LevelSpec(
      tileCount: tileCount,
      layers: isHard ? 5 : 4,
      motifCount: _between(10, 16, step, _waveLength - 1),
      motifPool: Motif.values,
      trayLimit: isHard ? 6 : 5,
    );
  }

  /// The whole number nearest to [step] / [steps] of the way from [from] to
  /// [to].
  static int _between(int from, int to, int step, int steps) =>
      from + (2 * (to - from) * step + steps) ~/ (2 * steps);
}

/// The calendar day as a number, such as 20270105. The time does not matter.
int dailySeed(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

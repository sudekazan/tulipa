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
  6: [Motif.carnation, Motif.cintamani, Motif.handsOnHips, Motif.cypress],
  16: [Motif.rosette, Motif.treeOfLife],
  24: [Motif.bird],
  31: [Motif.amulet],
  40: [Motif.sazLeaf],
  55: [Motif.burr],
};

/// Motifs that are new in [level]. Empty for most levels.
List<Motif> motifsUnlockedAt(int level) => _unlockLevels[level] ?? const [];

/// The next level after [level] that opens a motif, or null after the last one.
int? nextUnlockAfter(int level) =>
    _unlockLevels.keys.where((unlock) => unlock > level).firstOrNull;

/// The last level up to [level] that opened a motif.
int lastUnlockAt(int level) =>
    _unlockLevels.keys.lastWhere((unlock) => unlock <= level);

/// The level from which the daily puzzle can be played.
const dailyUnlockLevel = 6;

/// Every tenth level is clearly harder than the ones around it. The player is
/// told, and celebrates more after winning. Level 10 is too early for that, and
/// after level 100 all levels are hard.
bool isHardLevel(int level) => level >= 20 && level <= 100 && level % 10 == 0;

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
    this.newMotifs = const [],
    this.hideMatches = 0,
  });

  factory LevelSpec.forLevel(int level) {
    RangeError.checkNotNegative(level - 1, 'level');
    return switch (level) {
      <= 5 => _unlocked(
        level,
        1,
        5,
        tiles: (18, 27),
        motifs: (6, 6),
        layers: 2,
        trayLimit: 4,
      ),
      <= 30 => _unlocked(
        level,
        6,
        30,
        tiles: (36, 54),
        motifs: (9, 10),
        layers: 3,
        trayLimit: 4,
      ),
      <= 70 => _unlocked(
        level,
        31,
        70,
        tiles: (54, 72),
        motifs: (9, 10),
        layers: 4,
        trayLimit: 4,
      ),
      <= 100 => _unlocked(
        level,
        71,
        100,
        tiles: (75, 96),
        motifs: (10, 11),
        layers: 4,
        trayLimit: 5,
      ),
      _ => _wave((level - 101) ~/ _waveLength, (level - 1) % _waveLength),
    };
  }

  /// The daily puzzle is always as hard as levels 6–30. It only uses motifs
  /// that are open when the puzzle itself opens: the same for everyone, and no
  /// motif is seen before its level.
  factory LevelSpec.forDaily(DateTime date) {
    final random = SeededRandom(dailySeed(date) ^ 0x5EED);
    return LevelSpec(
      tileCount: 36 + 3 * random.nextInt(7),
      layers: 3,
      motifCount: 8 + random.nextInt(3),
      motifPool: unlockedMotifs(dailyUnlockLevel).toList(),
      trayLimit: 4,
    );
  }

  static const _waveLength = 10;

  final int tileCount;
  final int layers;
  final int motifCount;

  /// The motifs to choose [motifCount] from.
  final List<Motif> motifPool;

  /// Motifs from [motifPool] that must be in the level, because it opens them.
  final List<Motif> newMotifs;

  /// The most tiles that pile up in the tray when the level is played in the
  /// order it was made in.
  final int trayLimit;

  /// How often, in percent, a tile is put where it was still covered when the
  /// tile it matches was picked. The higher, the fewer matches lie open.
  final int hideMatches;

  static LevelSpec _unlocked(
    int level,
    int first,
    int last, {
    required (int, int) tiles,
    required (int, int) motifs,
    required int layers,
    required int trayLimit,
  }) {
    final step = level - first;
    final steps = last - first;
    return LevelSpec(
      tileCount: 3 * _between(tiles.$1 ~/ 3, tiles.$2 ~/ 3, step, steps),
      layers: layers,
      motifCount: _between(motifs.$1, motifs.$2, step, steps),
      motifPool: unlockedMotifs(level).toList(),
      newMotifs: motifsUnlockedAt(level),
      trayLimit: trayLimit,
    );
  }

  /// After level 100 every ten levels climb from 60 tiles to 96. Each [wave]
  /// hides more matches and has more motifs than the one before, up to the
  /// seventh, which starts at level 161.
  static LevelSpec _wave(int wave, int step) {
    final tileCount = 3 * _between(20, 32, step, _waveLength - 1);
    final height = wave < 6 ? wave : 6;
    return LevelSpec(
      tileCount: tileCount,
      layers: 4,
      motifCount: _between(9, 11, step, _waveLength - 1) + height ~/ 2,
      motifPool: Motif.values,
      trayLimit: tileCount >= 75 ? 5 : 4,
      hideMatches: 40 + 10 * height,
    );
  }

  /// The whole number nearest to [step] / [steps] of the way from [from] to
  /// [to].
  static int _between(int from, int to, int step, int steps) =>
      from + (2 * (to - from) * step + steps) ~/ (2 * steps);
}

/// The calendar day as a number, such as 20270105. The time does not matter.
int dailySeed(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

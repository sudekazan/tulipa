import 'board_layout.dart';
import 'game_state.dart';
import 'level_spec.dart';
import 'level_variants.dart';
import 'motif.dart';
import 'motif_dealer.dart';
import 'seeded_random.dart';
import 'tile.dart';

// Levels are the same on every phone because they only depend on a seed.
// Changing anything here, in the layouts or in the dealer changes the levels
// and daily puzzles of people who already play.

/// The tiles of [level]. Picking them in id order (0, 1, 2, …) wins.
///
/// Each level could have been dealt in many ways. [variant] is one of them, by
/// default the one that `tool/balance_levels.dart` chose.
List<Tile> generateLevel(int level, {int? variant}) {
  final spec = LevelSpec.forLevel(level);
  // A step of 5 visits all 14 shapes before one comes back.
  final shape = BoardShape.values[level * 5 % BoardShape.values.length];
  final random = SeededRandom(
    level + _variantStep * (variant ?? variantOf(level)),
  );
  while (true) {
    final tiles = _generate(spec, shape, random);
    if (level > 1 || _startsWithMatch(tiles)) return tiles;
  }
}

/// Keeps the seeds of all variants of all levels apart.
const _variantStep = 1000003;

/// The puzzle of the calendar day of [date], the same for every player.
/// Picking the tiles in id order wins.
List<Tile> generateDaily(DateTime date) {
  final random = SeededRandom(dailySeed(date));
  final shape = BoardShape.values[random.nextInt(BoardShape.values.length)];
  return _generate(LevelSpec.forDaily(date), shape, random);
}

List<Tile> _generate(LevelSpec spec, BoardShape shape, SeededRandom random) {
  final spots = buildLayout(shape, spec.tileCount, spec.layers, random);
  final motifs = _pickMotifs(spec, random);
  final order = dealMotifs(
    board: [
      for (final (i, spot) in spots.indexed)
        Tile(
          id: i,
          layer: spot.layer,
          x: spot.x,
          y: spot.y,
          // Only a stand-in: the dealer replaces it.
          motif: motifs.first,
        ),
    ],
    onBoard: countMotifs([
      for (var i = 0; i < spec.tileCount; i++)
        motifs[i ~/ GameState.matchSize % motifs.length],
    ]),
    trayLimit: spec.trayLimit,
    hideMatches: spec.hideMatches,
    random: random,
  );
  return [for (final (i, tile) in order.indexed) tile.copyWith(id: i)];
}

/// [LevelSpec.motifCount] motifs in random order, the new ones among them.
List<Motif> _pickMotifs(LevelSpec spec, SeededRandom random) {
  final picked = [...spec.newMotifs];
  final pool = [
    for (final motif in spec.motifPool)
      if (!picked.contains(motif)) motif,
  ];
  picked.forEach(pool.removeLookalikesOf);
  while (picked.length < spec.motifCount) {
    final motif = pool.removeAt(random.nextInt(pool.length));
    picked.add(motif);
    pool.removeLookalikesOf(motif);
  }
  return picked;
}

/// Two blue flower-like motifs that are easily mistaken for each other.
const _lookalikes = {Motif.seljukStar, Motif.rosette};

extension on List<Motif> {
  void removeLookalikesOf(Motif motif) {
    if (_lookalikes.contains(motif)) removeWhere(_lookalikes.contains);
  }
}

/// The first level teaches the game with three equal tiles that are open from
/// the start.
bool _startsWithMatch(List<Tile> tiles) {
  final match = tiles.take(GameState.matchSize);
  return match.every(
    (tile) =>
        tile.motif == tiles.first.motif &&
        !tiles.any((other) => other.covers(tile)),
  );
}

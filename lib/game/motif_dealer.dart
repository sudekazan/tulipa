import 'game_state.dart';
import 'motif.dart';
import 'seeded_random.dart';
import 'tile.dart';

typedef MotifCounts = Map<Motif, int>;

MotifCounts countMotifs(Iterable<Motif> motifs) {
  final counts = {for (final motif in Motif.values) motif: 0};
  for (final motif in motifs) {
    counts[motif] = counts[motif]! + 1;
  }
  return counts;
}

/// Whether play can go on without ever leaving more than [limit] tiles in the
/// tray, if the right tiles are open: there is room for a tile and its match,
/// or there is a pair to complete.
bool isTraySafe(MotifCounts tray, {int limit = GameState.trayCapacity - 1}) {
  final size = tray.values.fold(0, (sum, count) => sum + count);
  if (size < limit) return true;
  return size == limit &&
      tray.values.any((count) => count == GameState.matchSize - 1);
}

/// Empties [board] in a random legal order and gives each tile, as it comes
/// off, a motif from [onBoard] that keeps the tray safe.
///
/// Returns the tiles in the order they came off. Picking them in that order
/// wins, with tiles [inHold] picked in between where needed.
///
/// [hideMatches] is how often, in percent, a tile goes where it was still
/// covered when the tile it matches came off.
List<Tile> dealMotifs({
  required List<Tile> board,
  required MotifCounts onBoard,
  required SeededRandom random,
  MotifCounts? tray,
  MotifCounts? inHold,
  int trayLimit = GameState.trayCapacity - 1,
  int hideMatches = 0,
}) {
  final trayNow = {...tray ?? countMotifs(const [])};
  final boardLeft = {...onBoard};
  final holdLeft = {...inHold ?? countMotifs(const [])};
  final remaining = [...board];
  final dealt = <Tile>[];
  // The tiles that were open when a motif last came off.
  final openAtLast = <Motif, Set<int>>{};

  while (remaining.isNotEmpty) {
    final choices = [
      for (final motif in Motif.values)
        for (final source in [boardLeft, holdLeft])
          if (source[motif]! > 0 &&
              isTraySafe(_afterPick(trayNow, motif), limit: trayLimit))
            (motif: motif, source: source),
    ];
    final (:motif, :source) = choices[random.nextInt(choices.length)];
    source[motif] = source[motif]! - 1;
    final hasMatchInTray = trayNow[motif]! > 0;
    trayNow[motif] = _afterPick(trayNow, motif)[motif]!;

    if (identical(source, boardLeft)) {
      final open = [
        for (final tile in remaining)
          if (!remaining.any((other) => other.covers(tile))) tile,
      ];
      var places = open;
      // Without hiding no random number is drawn, so easier levels stay as
      // they were.
      if (hideMatches > 0 && hasMatchInTray) {
        final before = openAtLast[motif] ?? const {};
        final hidden = [
          for (final tile in open)
            if (!before.contains(tile.id)) tile,
        ];
        if (hidden.isNotEmpty && random.nextInt(100) < hideMatches) {
          places = hidden;
        }
      }
      openAtLast[motif] = {for (final tile in open) tile.id};
      final tile = places[random.nextInt(places.length)];
      remaining.remove(tile);
      dealt.add(tile.copyWith(motif: motif));
    }
  }
  return dealt;
}

MotifCounts _afterPick(MotifCounts tray, Motif motif) => {
  ...tray,
  motif: (tray[motif]! + 1) % GameState.matchSize,
};

import 'game_state.dart';
import 'motif.dart';
import 'seeded_random.dart';
import 'tile.dart';

/// Whether shuffling can help: there must be motifs to swap and the level must
/// be winnable afterwards. Check this before showing an ad.
///
/// Shuffling leaves the tray alone, so it cannot save a tray with six
/// different motifs: any next tile would be the seventh.
bool canShuffle(GameState state) =>
    state.status == GameStatus.playing &&
    {for (final tile in state.board) tile.motif}.length > 1 &&
    _isSafe(_countMotifs(state.tray));

/// Deals the motifs on the board out again so that the level can be won.
/// Tile positions, the tray and the hold stay the same.
GameState shuffleBoard(GameState state, SeededRandom random) {
  if (!canShuffle(state)) throw StateError('The board cannot be shuffled.');

  // By chance everything can land where it was. Try again when that happens,
  // but not forever: a small board may have only one winnable layout.
  const maxTries = 20;
  final before = [for (final tile in state.board) tile.motif];
  var motifs = before;
  for (var i = 0; i < maxTries && _sameMotifs(motifs, before); i++) {
    motifs = _dealWinnable(state, random);
  }
  return state.withBoardMotifs(motifs);
}

/// Empties the board in a random legal order and gives each tile, as it comes
/// off, a motif that keeps the tray safe. That order then wins the level.
List<Motif> _dealWinnable(GameState state, SeededRandom random) {
  final tray = _countMotifs(state.tray);
  final onBoard = _countMotifs(state.board);
  final inHold = _countMotifs(state.hold);
  final dealt = <int, Motif>{};
  final remaining = [...state.board];

  while (remaining.isNotEmpty) {
    final choices = [
      for (final motif in Motif.values)
        for (final source in [onBoard, inHold])
          if (source[motif]! > 0 && _isSafe(_afterPick(tray, motif)))
            (motif: motif, source: source),
    ];
    final (:motif, :source) = choices[random.nextInt(choices.length)];
    source[motif] = source[motif]! - 1;
    tray[motif] = _afterPick(tray, motif)[motif]!;

    if (identical(source, onBoard)) {
      final open = [
        for (final tile in remaining)
          if (!remaining.any((other) => other.covers(tile))) tile,
      ];
      final tile = open[random.nextInt(open.length)];
      remaining.remove(tile);
      dealt[tile.id] = motif;
    }
  }
  return [for (final tile in state.board) dealt[tile.id]!];
}

/// Whether a tray can always be played on when the right tiles are open:
/// it has room for a single tile and its match, or a pair to complete.
bool _isSafe(Map<Motif, int> tray) {
  final size = tray.values.fold(0, (sum, count) => sum + count);
  if (size < GameState.trayCapacity - 1) return true;
  return size == GameState.trayCapacity - 1 &&
      tray.values.any((count) => count == GameState.matchSize - 1);
}

Map<Motif, int> _afterPick(Map<Motif, int> tray, Motif motif) => {
  ...tray,
  motif: (tray[motif]! + 1) % GameState.matchSize,
};

Map<Motif, int> _countMotifs(List<Tile> tiles) => {
  for (final motif in Motif.values)
    motif: tiles.where((tile) => tile.motif == motif).length,
};

bool _sameMotifs(List<Motif> a, List<Motif> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

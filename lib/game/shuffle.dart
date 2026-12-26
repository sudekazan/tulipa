import 'game_state.dart';
import 'motif.dart';
import 'motif_dealer.dart';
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
    isTraySafe(_countTiles(state.tray));

/// Deals the motifs on the board out again so that the level can be won.
/// Tile positions, the tray and the hold stay the same.
GameState shuffleBoard(GameState state, SeededRandom random) {
  if (!canShuffle(state)) throw StateError('The board cannot be shuffled.');

  // By chance everything can land where it was. Try again when that happens,
  // but not forever: a small board may have only one winnable layout.
  const maxTries = 20;
  final before = {for (final tile in state.board) tile.id: tile.motif};
  var after = before;
  for (var i = 0; i < maxTries && _sameMotifs(before, after); i++) {
    after = {
      for (final tile in dealMotifs(
        board: state.board,
        onBoard: _countTiles(state.board),
        tray: _countTiles(state.tray),
        inHold: _countTiles(state.hold),
        random: random,
      ))
        tile.id: tile.motif,
    };
  }
  return state.withBoardMotifs([
    for (final tile in state.board) after[tile.id]!,
  ]);
}

MotifCounts _countTiles(List<Tile> tiles) =>
    countMotifs([for (final tile in tiles) tile.motif]);

bool _sameMotifs(Map<int, Motif> a, Map<int, Motif> b) =>
    a.keys.every((id) => a[id] == b[id]);

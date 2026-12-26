import 'package:tulipa/game/game_state.dart';
import 'package:tulipa/game/motif.dart';
import 'package:tulipa/game/tile.dart';

/// Tiles laid side by side on one layer, so all of them are open.
/// The id of each tile is its index in [motifs].
List<Tile> flatTiles(List<Motif> motifs) => [
  for (final (i, motif) in motifs.indexed)
    Tile(id: i, layer: 0, x: i * 2, y: 0, motif: motif),
];

/// Tiles stacked on one spot. Index 0 is on top, so only it is open.
List<Tile> stackedTiles(List<Motif> motifs) => [
  for (final (i, motif) in motifs.indexed)
    Tile(id: i, layer: motifs.length - i, x: 0, y: 0, motif: motif),
];

GameState pickAll(GameState state, Iterable<int> ids) =>
    ids.fold(state, (s, id) => s.pick(id));

List<int> idsOf(Iterable<Tile> tiles) => [for (final t in tiles) t.id];

/// Seven different motifs, three tiles each. Tile `m * 3 + k` has motif `m`.
final sevenMotifTiles = flatTiles([
  for (final motif in Motif.values.take(7)) ...[motif, motif, motif],
]);

/// Picks one tile of each of the seven motifs, which fills the tray.
GameState lostGame() =>
    pickAll(GameState.start(sevenMotifTiles), [0, 3, 6, 9, 12, 15, 18]);

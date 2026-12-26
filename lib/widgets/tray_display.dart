import '../game/game_state.dart';
import '../game/tile.dart';

/// A tile shown in the tray. While [clearing] it is already gone from the game
/// but still on screen for its last animation.
class TrayEntry {
  TrayEntry(this.tile);

  final Tile tile;
  bool clearing = false;
}

/// What the tray shows. It follows the game but keeps matched tiles a little
/// longer, so the third one can land before they disappear.
class TrayDisplay {
  TrayDisplay(GameState state)
    : entries = [for (final tile in state.tray) TrayEntry(tile)];

  List<TrayEntry> entries;

  /// Updates to [after]. Returns the entries that just matched.
  List<TrayEntry> update(GameState before, GameState after) {
    final picked = _pickedTile(before, after);
    if (picked == null) {
      entries = [for (final tile in after.tray) TrayEntry(tile)];
      return const [];
    }

    final entry = TrayEntry(picked);
    final lastSame = entries.lastIndexWhere(
      (e) => !e.clearing && e.tile.motif == picked.motif,
    );
    entries.insert(lastSame == -1 ? entries.length : lastSame + 1, entry);
    if (after.tray.any((tile) => tile.id == picked.id)) return const [];

    final match = [
      for (final e in entries)
        if (!e.clearing && e.tile.motif == picked.motif) e,
    ];
    for (final e in match) {
      e.clearing = true;
    }
    return match;
  }

  void remove(List<TrayEntry> cleared) =>
      entries.removeWhere((entry) => cleared.contains(entry));

  /// The tile that moved into the tray, or null if something else happened.
  static Tile? _pickedTile(GameState before, GameState after) {
    final left = {
      for (final tile in [...after.board, ...after.hold]) tile.id,
    };
    final gone = [
      for (final tile in [...before.board, ...before.hold])
        if (!left.contains(tile.id)) tile,
    ];
    return gone.length == 1 ? gone.single : null;
  }
}

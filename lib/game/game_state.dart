import 'motif.dart';
import 'tile.dart';

enum GameStatus { playing, won, lost }

/// One moment of a level. Never changes: every action returns a new state.
///
/// Actions throw a [StateError] when they are not allowed, so check the
/// matching `can…` getter first.
class GameState {
  GameState._({
    required List<Tile> board,
    required List<Tile> tray,
    required List<Tile> hold,
    required List<_Move> moves,
    required this.undosLeft,
    required this.continueUsed,
  }) : board = List.unmodifiable(board),
       tray = List.unmodifiable(tray),
       hold = List.unmodifiable(hold),
       _moves = List.unmodifiable(moves);

  /// Starts a level. Throws an [ArgumentError] if [tiles] is not a valid level.
  factory GameState.start(List<Tile> tiles) {
    _validate(tiles);
    return GameState._(
      board: tiles,
      tray: const [],
      hold: const [],
      moves: const [],
      undosLeft: maxUndos,
      continueUsed: false,
    );
  }

  /// Reads what [toJson] wrote.
  factory GameState.fromJson(Map<String, dynamic> json) {
    List<Tile> tiles(String key) => [
      for (final tile in json[key] as List)
        Tile.fromJson(tile as Map<String, dynamic>),
    ];
    return GameState._(
      board: tiles('board'),
      tray: tiles('tray'),
      hold: tiles('hold'),
      moves: [
        for (final move in json['moves'] as List)
          _Move.fromJson(move as Map<String, dynamic>),
      ],
      undosLeft: json['undosLeft'] as int,
      continueUsed: json['continueUsed'] as bool,
    );
  }

  static const trayCapacity = 7;
  static const matchSize = 3;
  static const maxUndos = 3;
  static const continueSize = 3;

  /// Tiles still on the board.
  final List<Tile> board;

  /// Tiles in the tray, from left to right.
  final List<Tile> tray;

  /// Tiles set aside by [continueGame]. They can be picked at any time.
  final List<Tile> hold;

  final int undosLeft;
  final bool continueUsed;

  /// Picks that can still be taken back, oldest first.
  final List<_Move> _moves;

  GameStatus get status {
    if (tray.length >= trayCapacity) return GameStatus.lost;
    if (board.isEmpty && tray.isEmpty && hold.isEmpty) return GameStatus.won;
    return GameStatus.playing;
  }

  /// Whether no other tile lies on top of [tile].
  bool isOpen(Tile tile) => !board.any((other) => other.covers(tile));

  /// Every tile that can be picked now: open board tiles and held tiles.
  List<Tile> get pickableTiles => status == GameStatus.playing
      ? [...board.where(isOpen), ...hold]
      : const [];

  bool canPick(int tileId) => pickableTiles.any((tile) => tile.id == tileId);

  /// Moves a tile to the tray and clears its match if it is the third one.
  GameState pick(int tileId) {
    if (!canPick(tileId)) throw StateError('Tile $tileId cannot be picked.');

    final fromHold = hold.any((tile) => tile.id == tileId);
    final source = [...(fromHold ? hold : board)];
    final index = source.indexWhere((tile) => tile.id == tileId);
    final tile = source.removeAt(index);

    final newTray = [...tray];
    final lastSame = newTray.lastIndexWhere((t) => t.motif == tile.motif);
    newTray.insert(lastSame == -1 ? newTray.length : lastSame + 1, tile);

    final matched =
        newTray.where((t) => t.motif == tile.motif).length == matchSize;
    if (matched) newTray.removeWhere((t) => t.motif == tile.motif);

    return _copyWith(
      board: fromHold ? null : source,
      hold: fromHold ? source : null,
      tray: newTray,
      // A cleared match never comes back, so older picks are final too.
      moves: matched
          ? const []
          : [
              ..._moves,
              _Move(tileId: tileId, fromHold: fromHold, index: index),
            ],
    );
  }

  bool get canUndo =>
      status == GameStatus.playing && undosLeft > 0 && _moves.isNotEmpty;

  /// Puts the last picked tile back where it came from.
  GameState undo() {
    if (!canUndo) throw StateError('There is nothing to undo.');

    final move = _moves.last;
    final newTray = [...tray];
    final tile = newTray.removeAt(
      newTray.indexWhere((tile) => tile.id == move.tileId),
    );
    final target = [...(move.fromHold ? hold : board)]
      ..insert(move.index, tile);

    return _copyWith(
      board: move.fromHold ? null : target,
      hold: move.fromHold ? target : null,
      tray: newTray,
      moves: _moves.sublist(0, _moves.length - 1),
      undosLeft: undosLeft - 1,
    );
  }

  bool get canContinue => status == GameStatus.lost && !continueUsed;

  /// Sets the last tiles of a full tray aside so that the level goes on.
  GameState continueGame() {
    if (!canContinue) throw StateError('The level cannot be continued.');

    final keep = tray.length - continueSize;
    return _copyWith(
      tray: tray.sublist(0, keep),
      hold: [...hold, ...tray.sublist(keep)],
      moves: const [],
      continueUsed: true,
    );
  }

  /// Gives the board tiles new motifs, in [board] order.
  ///
  /// Only for `shuffleBoard`, which makes sure the level can still be won.
  GameState withBoardMotifs(List<Motif> motifs) {
    if (motifs.length != board.length) {
      throw ArgumentError.value(motifs, 'motifs', 'One per board tile needed.');
    }
    return _copyWith(
      board: [
        for (final (i, tile) in board.indexed) tile.copyWith(motif: motifs[i]),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
    'board': [for (final tile in board) tile.toJson()],
    'tray': [for (final tile in tray) tile.toJson()],
    'hold': [for (final tile in hold) tile.toJson()],
    'moves': [for (final move in _moves) move.toJson()],
    'undosLeft': undosLeft,
    'continueUsed': continueUsed,
  };

  GameState _copyWith({
    List<Tile>? board,
    List<Tile>? tray,
    List<Tile>? hold,
    List<_Move>? moves,
    int? undosLeft,
    bool? continueUsed,
  }) => GameState._(
    board: board ?? this.board,
    tray: tray ?? this.tray,
    hold: hold ?? this.hold,
    moves: moves ?? _moves,
    undosLeft: undosLeft ?? this.undosLeft,
    continueUsed: continueUsed ?? this.continueUsed,
  );

  static void _validate(List<Tile> tiles) {
    if (tiles.isEmpty) throw ArgumentError('A level needs tiles.');
    if ({for (final tile in tiles) tile.id}.length != tiles.length) {
      throw ArgumentError('Tile ids must be unique.');
    }
    for (final motif in Motif.values) {
      final count = tiles.where((tile) => tile.motif == motif).length;
      if (count % matchSize != 0) {
        throw ArgumentError('${motif.name} has $count tiles.');
      }
    }
    for (final (i, tile) in tiles.indexed) {
      for (final other in tiles.skip(i + 1)) {
        if (tile.layer == other.layer && tile.overlaps(other)) {
          throw ArgumentError('$tile and $other overlap.');
        }
      }
    }
  }
}

class _Move {
  const _Move({
    required this.tileId,
    required this.fromHold,
    required this.index,
  });

  factory _Move.fromJson(Map<String, dynamic> json) => _Move(
    tileId: json['tileId'] as int,
    fromHold: json['fromHold'] as bool,
    index: json['index'] as int,
  );

  final int tileId;
  final bool fromHold;

  /// Position in the list the tile was taken from.
  final int index;

  Map<String, dynamic> toJson() => {
    'tileId': tileId,
    'fromHold': fromHold,
    'index': index,
  };
}

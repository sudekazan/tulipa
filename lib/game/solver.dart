import 'game_state.dart';
import 'motif.dart';

enum SolveStatus {
  solved,

  /// Every order was tried and none of them wins.
  unsolvable,

  /// The search hit its step limit before it could tell.
  unknown,
}

class SolveResult {
  const SolveResult(this.status, [this.tileIds = const []]);

  final SolveStatus status;

  /// Tiles to pick, in order, to win. Empty unless [status] is solved.
  final List<int> tileIds;

  /// The tile the hint points at.
  int? get nextTileId => tileIds.firstOrNull;
}

/// Looks for a way to win from [state] without using any helpers.
SolveResult solve(GameState state, {int maxSteps = 100000}) =>
    switch (state.status) {
      GameStatus.won => const SolveResult(SolveStatus.solved),
      GameStatus.lost => const SolveResult(SolveStatus.unsolvable),
      GameStatus.playing => _Search(state, maxSteps).run(),
    };

/// Depth-first search over the tiles left on the board and in the hold.
class _Search {
  _Search(GameState state, this._stepsLeft)
    : _ids = [
        for (final tile in [...state.board, ...state.hold]) tile.id,
      ],
      _motifs = [
        for (final tile in [...state.board, ...state.hold]) tile.motif.index,
      ] {
    final board = state.board;
    _taken = List.filled(_ids.length, false);
    _coverCount = List.filled(_ids.length, 0);
    _coveredTiles = List.generate(_ids.length, (_) => []);
    for (var top = 0; top < board.length; top++) {
      for (var bottom = 0; bottom < board.length; bottom++) {
        if (board[top].covers(board[bottom])) {
          _coveredTiles[top].add(bottom);
          _coverCount[bottom]++;
        }
      }
    }
    for (final tile in state.tray) {
      _trayCounts[tile.motif.index]++;
      _traySize++;
    }
  }

  final List<int> _ids;
  final List<int> _motifs;
  late final List<bool> _taken;

  /// How many remaining tiles lie on top of each tile.
  late final List<int> _coverCount;
  late final List<List<int>> _coveredTiles;

  final _trayCounts = List.filled(Motif.values.length, 0);
  var _traySize = 0;

  final _path = <int>[];

  /// Sets of taken tiles that cannot be won. The tray's contents follow from
  /// the taken tiles, so they do not have to be part of the key.
  final _deadEnds = <String>{};
  int _stepsLeft;

  SolveResult run() {
    if (_visit()) {
      return SolveResult(SolveStatus.solved, [for (final i in _path) _ids[i]]);
    }
    return SolveResult(
      _stepsLeft <= 0 ? SolveStatus.unknown : SolveStatus.unsolvable,
    );
  }

  bool _visit() {
    if (_path.length == _ids.length) return true;
    if (--_stepsLeft <= 0) return false;

    final key = _key();
    if (_deadEnds.contains(key)) return false;

    for (final tile in _orderedChoices()) {
      final motif = _motifs[tile];
      final completes = _trayCounts[motif] == GameState.matchSize - 1;
      if (!completes && _traySize + 1 >= GameState.trayCapacity) continue;

      _take(tile, motif, completes);
      if (_visit()) return true;
      _putBack(tile, motif, completes);
      if (_stepsLeft <= 0) return false;
    }
    _deadEnds.add(key);
    return false;
  }

  void _take(int tile, int motif, bool completes) {
    _taken[tile] = true;
    for (final covered in _coveredTiles[tile]) {
      _coverCount[covered]--;
    }
    _trayCounts[motif] = completes ? 0 : _trayCounts[motif] + 1;
    _traySize += completes ? 1 - GameState.matchSize : 1;
    _path.add(tile);
  }

  void _putBack(int tile, int motif, bool completes) {
    _path.removeLast();
    _traySize -= completes ? 1 - GameState.matchSize : 1;
    _trayCounts[motif] = completes
        ? GameState.matchSize - 1
        : _trayCounts[motif] - 1;
    for (final covered in _coveredTiles[tile]) {
      _coverCount[covered]++;
    }
    _taken[tile] = false;
  }

  /// Open tiles, most promising first: those closest to a match, then those
  /// with more open copies, then those that uncover more tiles.
  List<int> _orderedChoices() {
    final open = [
      for (var i = 0; i < _ids.length; i++)
        if (!_taken[i] && _coverCount[i] == 0) i,
    ];
    final openCopies = List.filled(Motif.values.length, 0);
    for (final tile in open) {
      openCopies[_motifs[tile]]++;
    }
    int score(int tile) {
      final motif = _motifs[tile];
      final uncovers = _coveredTiles[tile]
          .where((covered) => _coverCount[covered] == 1)
          .length;
      return _trayCounts[motif] * 10000 + openCopies[motif] * 100 + uncovers;
    }

    final scores = {for (final tile in open) tile: score(tile)};
    return open..sort((a, b) {
      final byScore = scores[b]!.compareTo(scores[a]!);
      return byScore != 0 ? byScore : a.compareTo(b);
    });
  }

  String _key() {
    final codes = List.filled((_ids.length + 15) ~/ 16, 0);
    for (var i = 0; i < _ids.length; i++) {
      if (_taken[i]) codes[i >> 4] |= 1 << (i & 15);
    }
    return String.fromCharCodes(codes);
  }
}

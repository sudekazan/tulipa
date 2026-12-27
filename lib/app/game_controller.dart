import 'package:flutter/foundation.dart';

import '../game/game_state.dart';
import '../game/level_generator.dart';
import '../game/level_pack.dart';
import '../game/seeded_random.dart';
import '../game/shuffle.dart';
import '../game/solver.dart';
import '../game/tile.dart';
import 'progress.dart';

/// Why a hint can or cannot be given right now.
enum HintCheck {
  available,

  /// The level can no longer be won as it is, but shuffling saves it.
  shuffleInstead,

  /// The level can no longer be won and shuffling does not help either.
  stuck,
}

/// Runs one game and saves it after every move.
class GameController extends ChangeNotifier {
  GameController._(
    this._progress, {
    required this.level,
    required this.day,
    required this.tiles,
    required GameState? saved,
  }) : _state = saved ?? GameState.start(tiles);

  factory GameController.level(Progress progress, LevelPack pack, int level) =>
      GameController._(
        progress,
        level: level,
        day: null,
        tiles: pack.tilesFor(level),
        saved: progress.savedLevelGame(level),
      );

  factory GameController.daily(Progress progress, DateTime day) =>
      GameController._(
        progress,
        level: null,
        day: day,
        tiles: generateDaily(day),
        saved: progress.savedDailyGame(day),
      );

  final Progress _progress;

  /// The level number, or null for a daily puzzle.
  final int? level;

  /// The day of a daily puzzle, or null for a level.
  final DateTime? day;

  /// All tiles of the game as it starts.
  final List<Tile> tiles;

  GameState _state;
  GameState get state => _state;

  int? _hintedTileId;

  /// How often the board was shuffled. The screen shows each time.
  int get shuffles => _shuffles;
  int _shuffles = 0;

  bool get isDaily => day != null;

  /// Tiles that glow: the hint, or the first match of the very first level.
  Set<int> get glowingTileIds {
    if (_hintedTileId case final id?) return {id};
    return _lessonTileIds;
  }

  /// Which sentence of the lesson to show, or null when there is none.
  int? get lessonStep {
    if (level != 1) return null;
    final step = (tiles.length - _state.board.length) ~/ GameState.matchSize;
    return step < 3 ? step : null;
  }

  /// The first match of the first level is shown to the player: its first three tiles match, are
  /// open and glow until they are gone.
  Set<int> get _lessonTileIds {
    if (level != 1) return const {};
    final left = {
      for (final tile in [..._state.board, ..._state.tray])
        if (tile.id < GameState.matchSize) tile.id,
    };
    // Matching them with other tiles also ends the lesson.
    if (left.length < GameState.matchSize) return const {};
    return left;
  }

  void pick(int tileId) {
    if (!_state.canPick(tileId)) return;
    _change(_state.pick(tileId));
  }

  void undo() {
    if (_state.canUndo) _change(_state.undo());
  }

  void restart() => _change(GameState.start(tiles));

  /// Check this before showing an ad for a hint.
  HintCheck checkHint() => switch (solve(_state).status) {
    SolveStatus.solved => HintCheck.available,
    SolveStatus.unsolvable || SolveStatus.unknown =>
      canShuffle(_state) ? HintCheck.shuffleInstead : HintCheck.stuck,
  };

  void showHint() {
    _hintedTileId = solve(_state).nextTileId;
    notifyListeners();
  }

  /// Check this before showing an ad for a shuffle.
  bool get canShuffleBoard => canShuffle(_state);

  void shuffle() {
    if (!canShuffleBoard) return;
    _shuffles++;
    // Shuffling does not have to be the same for everyone, only winnable.
    final seed = DateTime.now().microsecondsSinceEpoch;
    _change(shuffleBoard(_state, SeededRandom(seed)));
  }

  void continueGame() {
    if (_state.canContinue) _change(_state.continueGame());
  }

  void _change(GameState next) {
    _state = next;
    _hintedTileId = null;
    if (next.status == GameStatus.won) {
      if (day case final day?) {
        _progress.completeDaily(day);
      } else {
        _progress.completeLevel(level!);
      }
    } else if (day case final day?) {
      _progress.saveDailyGame(day, next);
    } else {
      _progress.saveLevelGame(level!, next);
    }
    notifyListeners();
  }
}

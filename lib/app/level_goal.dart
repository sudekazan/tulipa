import '../game/level_spec.dart';
import '../game/motif.dart';
import 'backdrop.dart';

/// What the player is on the way to: the next motifs or, when all of them are
/// open, the next background.
class LevelGoal {
  const LevelGoal._({
    required this.motifs,
    required this.levelsLeft,
    required this.levelsInAll,
  });

  /// The goal while [level] is the one to play.
  factory LevelGoal.at(int level) {
    if (nextUnlockAfter(level) case final next?) {
      return LevelGoal._(
        motifs: motifsUnlockedAt(next),
        levelsLeft: next - level,
        levelsInAll: next - lastUnlockAt(level),
      );
    }
    return LevelGoal._(
      motifs: const [],
      levelsLeft: Backdrop.levelsEach - (level - 1) % Backdrop.levelsEach,
      levelsInAll: Backdrop.levelsEach,
    );
  }

  /// The goal as seen right after winning [level]. It can just be reached.
  factory LevelGoal.afterWinning(int level) {
    final before = LevelGoal.at(level);
    return LevelGoal._(
      motifs: before.motifs,
      levelsLeft: before.levelsLeft - 1,
      levelsInAll: before.levelsInAll,
    );
  }

  /// Empty when the goal is a new background.
  final List<Motif> motifs;

  /// Levels still to win. 0 means that the next level brings it.
  final int levelsLeft;
  final int levelsInAll;

  double get fraction => 1 - levelsLeft / levelsInAll;

  /// How much one won level adds to [fraction].
  double get step => 1 / levelsInAll;
}

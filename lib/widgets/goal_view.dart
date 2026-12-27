import 'package:material_ui/material_ui.dart';

import '../app/backdrop.dart';
import '../app/level_goal.dart';
import '../app/theme.dart';
import '../l10n/app_localizations.dart';
import 'tile_view.dart';

/// Shows how far the next motif or background is.
class GoalView extends StatelessWidget {
  const GoalView(this.goal, {super.key, this.justWon = false});

  final LevelGoal goal;

  /// Lets the bar grow by the level that was just won.
  final bool justWon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final backdrop = Backdrop.of(context);
    final start = goal.fraction - (justWon ? goal.step : 0);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: backdrop.tray,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          if (goal.motifs.isEmpty)
            const Icon(Icons.palette_rounded, color: AppColors.tileFace)
          else
            SizedBox(
              width: 34,
              child: TileView(motif: goal.motifs.first, asShadow: true),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.motifs.isEmpty
                      ? l10n.goalColor(goal.levelsLeft)
                      : l10n.goalMotif(goal.levelsLeft),
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
                const SizedBox(height: 7),
                TweenAnimationBuilder(
                  tween: Tween(begin: start, end: goal.fraction),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                    color: AppColors.tileFace,
                    backgroundColor: backdrop.traySlot,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

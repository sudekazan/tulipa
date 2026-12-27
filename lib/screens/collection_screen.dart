import 'package:material_ui/material_ui.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../game/level_spec.dart';
import '../game/motif.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/motif_info.dart';
import '../widgets/tile_view.dart';

/// The 16 motif cards. Those still locked are shown as shadows.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unlocked = Services.of(context).progress.unlocked;
    // In the order in which they open.
    final motifs = unlockedMotifs(1000).toList();
    return Scaffold(
      body: PatternBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ScreenHeader(l10n.collection),
              Text(
                l10n.collectionProgress(unlocked.length, Motif.values.length),
                style: const TextStyle(fontSize: 14, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    4,
                    16,
                    16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: motifs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _MotifCard(
                    motifs[index],
                    isUnlocked: unlocked.contains(motifs[index]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MotifCard extends StatelessWidget {
  const _MotifCard(this.motif, {required this.isUnlocked});

  final Motif motif;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: isUnlocked ? AppColors.tileFace : AppColors.tray,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isUnlocked ? () => showMotif(context, motif) : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                child: TileView(
                  motif: motif,
                  asShadow: !isUnlocked,
                  covered: !isUnlocked,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: isUnlocked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            motif.title(l10n),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                          Text(
                            motif.meaning(l10n),
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        l10n.lockedMotif(motif.unlockLevel),
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
              ),
              if (isUnlocked)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.inkSoft,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import '../game/motif.dart';
import '../l10n/app_localizations.dart';

extension MotifInfo on Motif {
  String get asset => 'assets/motifs/$name.png';

  String title(AppLocalizations l10n) => switch (this) {
    Motif.tulip => l10n.motifTulip,
    Motif.carnation => l10n.motifCarnation,
    Motif.pomegranate => l10n.motifPomegranate,
    Motif.cypress => l10n.motifCypress,
    Motif.cintamani => l10n.motifCintamani,
    Motif.rosette => l10n.motifRosette,
    Motif.sazLeaf => l10n.motifSazLeaf,
    Motif.seljukStar => l10n.motifSeljukStar,
    Motif.handsOnHips => l10n.motifHandsOnHips,
    Motif.ramsHorn => l10n.motifRamsHorn,
    Motif.eye => l10n.motifEye,
    Motif.burr => l10n.motifBurr,
    Motif.amulet => l10n.motifAmulet,
    Motif.runningWater => l10n.motifRunningWater,
    Motif.treeOfLife => l10n.motifTreeOfLife,
    Motif.bird => l10n.motifBird,
  };

  String meaning(AppLocalizations l10n) => switch (this) {
    Motif.tulip => l10n.meaningTulip,
    Motif.carnation => l10n.meaningCarnation,
    Motif.pomegranate => l10n.meaningPomegranate,
    Motif.cypress => l10n.meaningCypress,
    Motif.cintamani => l10n.meaningCintamani,
    Motif.rosette => l10n.meaningRosette,
    Motif.sazLeaf => l10n.meaningSazLeaf,
    Motif.seljukStar => l10n.meaningSeljukStar,
    Motif.handsOnHips => l10n.meaningHandsOnHips,
    Motif.ramsHorn => l10n.meaningRamsHorn,
    Motif.eye => l10n.meaningEye,
    Motif.burr => l10n.meaningBurr,
    Motif.amulet => l10n.meaningAmulet,
    Motif.runningWater => l10n.meaningRunningWater,
    Motif.treeOfLife => l10n.meaningTreeOfLife,
    Motif.bird => l10n.meaningBird,
  };

  /// Two sentences about where the motif comes from.
  String story(AppLocalizations l10n) => switch (this) {
    Motif.tulip => l10n.storyTulip,
    Motif.carnation => l10n.storyCarnation,
    Motif.pomegranate => l10n.storyPomegranate,
    Motif.cypress => l10n.storyCypress,
    Motif.cintamani => l10n.storyCintamani,
    Motif.rosette => l10n.storyRosette,
    Motif.sazLeaf => l10n.storySazLeaf,
    Motif.seljukStar => l10n.storySeljukStar,
    Motif.handsOnHips => l10n.storyHandsOnHips,
    Motif.ramsHorn => l10n.storyRamsHorn,
    Motif.eye => l10n.storyEye,
    Motif.burr => l10n.storyBurr,
    Motif.amulet => l10n.storyAmulet,
    Motif.runningWater => l10n.storyRunningWater,
    Motif.treeOfLife => l10n.storyTreeOfLife,
    Motif.bird => l10n.storyBird,
  };
}

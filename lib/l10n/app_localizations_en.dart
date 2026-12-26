// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tulipa';

  @override
  String get play => 'Play';

  @override
  String level(int number) {
    return 'Level $number';
  }

  @override
  String get dailyPuzzle => 'Daily puzzle';

  @override
  String get dailyReady => 'Today’s puzzle is ready';

  @override
  String get dailyDone => 'Done. A new one comes tomorrow';

  @override
  String dailyStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get collection => 'Collection';

  @override
  String collectionProgress(int count, int total) {
    return '$count of $total motifs';
  }

  @override
  String lockedMotif(int number) {
    return 'Opens at level $number';
  }

  @override
  String get settings => 'Settings';

  @override
  String get music => 'Music';

  @override
  String get sound => 'Sound effects';

  @override
  String get vibration => 'Vibration';

  @override
  String get reminder => 'Daily reminder';

  @override
  String get reminderInfo => 'At most one a day, at 19:00';

  @override
  String get reminderBlocked =>
      'Notifications are off for Tulipa. You can turn them on in your phone’s settings.';

  @override
  String get reminderTitle => 'Your daily puzzle is waiting';

  @override
  String get reminderBody => 'A calm break with a few tiles?';

  @override
  String get reminderChannel => 'Daily reminder';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Same as phone';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get adChoices => 'Ad consent';

  @override
  String get adChoicesNotNeeded =>
      'There is no ad consent to change in your region.';

  @override
  String get undo => 'Undo';

  @override
  String undosLeft(int count) {
    return '$count left';
  }

  @override
  String get hint => 'Hint';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get watchAd => 'watch an ad';

  @override
  String get needsInternet => 'needs internet';

  @override
  String get noAdNow => 'No ad right now';

  @override
  String get adLoading => 'getting ready';

  @override
  String get hintShuffleInstead =>
      'There is no way to win from here. Try a shuffle.';

  @override
  String get hintStuck =>
      'There is no way to win from here. Undo or start over.';

  @override
  String get shuffleUseless => 'A shuffle cannot help here.';

  @override
  String get pause => 'Pause';

  @override
  String get paused => 'Paused';

  @override
  String get resume => 'Keep playing';

  @override
  String get restart => 'Start over';

  @override
  String get home => 'Home';

  @override
  String get back => 'Back';

  @override
  String get won => 'Well done!';

  @override
  String levelDone(int number) {
    return 'Level $number complete';
  }

  @override
  String get dailyWon => 'You solved today’s puzzle';

  @override
  String get nextLevel => 'Next level';

  @override
  String get lost => 'The tray is full';

  @override
  String get lostInfo => 'Set 3 tiles aside and go on, or start over.';

  @override
  String get lostNoContinue => 'Try again, there is always a way to win.';

  @override
  String get continueGame => 'Continue';

  @override
  String get continueReward => 'watch an ad, 3 tiles go aside';

  @override
  String get newMotif => 'New motif';

  @override
  String get firstMotifs => 'Your first motifs';

  @override
  String get addedToCollection => 'Added to your collection';

  @override
  String coveredTile(String motif) {
    return '$motif, covered';
  }

  @override
  String get motifTulip => 'Tulip';

  @override
  String get meaningTulip => 'Oneness of God in Sufism';

  @override
  String get motifCarnation => 'Carnation';

  @override
  String get meaningCarnation => 'Life and renewal';

  @override
  String get motifPomegranate => 'Pomegranate';

  @override
  String get meaningPomegranate => 'Plenty, abundance, fertility';

  @override
  String get motifCypress => 'Cypress';

  @override
  String get meaningCypress => 'Immortality, patience';

  @override
  String get motifCintamani => 'Çintemani';

  @override
  String get meaningCintamani => 'Power, strength, sovereignty';

  @override
  String get motifRosette => 'Penç';

  @override
  String get meaningRosette => 'A flower seen from above';

  @override
  String get motifSazLeaf => 'Saz leaf';

  @override
  String get meaningSazLeaf => 'Ornamental leaf';

  @override
  String get motifSeljukStar => 'Seljuk star';

  @override
  String get meaningSeljukStar => 'Geometric ornament';

  @override
  String get motifHandsOnHips => 'Elibelinde (hands on hips)';

  @override
  String get meaningHandsOnHips => 'Motherhood, abundance';

  @override
  String get motifRamsHorn => 'Ram’s horn';

  @override
  String get meaningRamsHorn => 'Power, manhood, abundance';

  @override
  String get motifEye => 'Eye';

  @override
  String get meaningEye => 'Protection from the evil eye';

  @override
  String get motifBurr => 'Burdock';

  @override
  String get meaningBurr => 'Protection and plenty';

  @override
  String get motifAmulet => 'Amulet';

  @override
  String get meaningAmulet => 'Protection, luck';

  @override
  String get motifRunningWater => 'Running water';

  @override
  String get meaningRunningWater => 'Water and life';

  @override
  String get motifTreeOfLife => 'Tree of life';

  @override
  String get meaningTreeOfLife => 'Immortality';

  @override
  String get motifBird => 'Bird';

  @override
  String get meaningBird => 'Luck, happiness, power';
}

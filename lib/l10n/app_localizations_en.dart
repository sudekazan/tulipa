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
      one: 'Your streak has begun',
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
  String version(String number) {
    return 'Version $number';
  }

  @override
  String get hardLevel => 'Hard level';

  @override
  String get wonHard => 'You beat a hard level!';

  @override
  String get support => 'Support';

  @override
  String supportNotOpened(String address) {
    return 'The page could not be opened. You can find it at $address.';
  }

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
  String get restartQuestion => 'Start over now?';

  @override
  String get restartInfo => 'Your moves so far will be lost.';

  @override
  String get restartCancel => 'Keep playing';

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
  String get lost => 'All 7 places are full';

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
  String get meaningSazLeaf => 'A curved leaf of Ottoman art';

  @override
  String get motifSeljukStar => 'Seljuk star';

  @override
  String get meaningSeljukStar => 'The star of Seljuk tiles';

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

  @override
  String get lessonTap => 'Tap the glowing tiles';

  @override
  String get lessonMatch => 'Three of the same disappear';

  @override
  String get lessonFull => 'If all 7 places fill up, you lose';

  @override
  String get coveredTip => 'Take the tile on top of it first.';

  @override
  String get free => 'free';

  @override
  String get undoNeedsTile => 'pick a tile first';

  @override
  String get undoNotAfterMatch => 'a match stays';

  @override
  String get noUndosLeft => 'none left';

  @override
  String get goOn => 'Go on';

  @override
  String get close => 'Close';

  @override
  String get reminderOffer => 'Shall I remind you tomorrow?';

  @override
  String get reminderYes => 'Yes, remind me';

  @override
  String get reminderNo => 'No, thanks';

  @override
  String get reminderTitleEarly => 'Your tiles are waiting';

  @override
  String get storyTulip =>
      'In Ottoman script, the word for tulip has the same letters as Allah. That made it a holy flower, loved on tiles, mosques and fabrics.';

  @override
  String get storyCarnation =>
      'It blooms for a long time, so it was thought to show the power and renewal of life. İznik potters often drew it with tulips, roses and hyacinths.';

  @override
  String get storyPomegranate =>
      'One fruit carries many seeds. In weaving it is read as a wish for plenty and for many children.';

  @override
  String get storyCypress =>
      'A tree that stays green all year and lives very long. Weavers also draw it as the tree of life.';

  @override
  String get storyCintamani =>
      'Three balls and a pair of wavy lines, seen on carpets and tiles. The name comes from a Sanskrit word for a jewel that grants wishes.';

  @override
  String get storyRosette =>
      'An open flower, drawn simply and from above. It is common on tiles and in the decoration of old books.';

  @override
  String get storySazLeaf =>
      'It comes from the saz style of 16th-century Ottoman art: a long, curved leaf with teeth like a saw.';

  @override
  String get storySeljukStar =>
      'Seljuk palaces were covered with star-shaped tiles. At Kubadabad Palace, turquoise crosses fill the space between the stars.';

  @override
  String get storyHandsOnHips =>
      'A woman standing with her hands on her hips. On kilims she stands for motherhood and fertility, often together with the ram’s horn.';

  @override
  String get storyRamsHorn =>
      'Taken from the curled horns of a ram, a sign of power and manhood. Joined with hands on hips, it stands for fertility.';

  @override
  String get storyEye =>
      'People believed that an eye could turn away an evil look. Weavers put it on kilims to keep their family safe.';

  @override
  String get storyBurr =>
      'A prickly plant that sticks to everything. It is believed to keep the evil eye away, and with many flowers it stands for plenty.';

  @override
  String get storyAmulet =>
      'A prayer folded into a triangle of cloth. For the weaver this was not a picture but a real amulet that protects.';

  @override
  String get storyRunningWater =>
      'It shows flowing water. Fresh water was vital for nomad families, so it is found on many kilims.';

  @override
  String get storyTreeOfLife =>
      'It carries the wish for immortality. It can be drawn as different plants, such as a cypress, a pomegranate, an oak or a vine.';

  @override
  String get storyBird =>
      'Doves and nightingales meant good luck, owls and ravens bad luck. A bird can also stand for news that is awaited.';

  @override
  String dailyLocked(int number) {
    return 'Opens after level $number';
  }

  @override
  String goalMotif(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count levels to a new motif',
      one: '1 level to a new motif',
      zero: 'A new motif in the next level',
    );
    return '$_temp0';
  }

  @override
  String goalColor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count levels until the color changes',
      one: '1 level until the color changes',
      zero: 'The color changes in the next level',
    );
    return '$_temp0';
  }
}

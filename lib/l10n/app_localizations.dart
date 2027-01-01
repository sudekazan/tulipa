import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Tulipa'**
  String get appTitle;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String level(int number);

  /// No description provided for @dailyPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Daily puzzle'**
  String get dailyPuzzle;

  /// No description provided for @dailyReady.
  ///
  /// In en, this message translates to:
  /// **'Today’s puzzle is ready'**
  String get dailyReady;

  /// No description provided for @dailyDone.
  ///
  /// In en, this message translates to:
  /// **'Done. A new one comes tomorrow'**
  String get dailyDone;

  /// No description provided for @dailyStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your streak has begun} other{{count} days in a row}}'**
  String dailyStreak(int count);

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @collectionProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} motifs'**
  String collectionProgress(int count, int total);

  /// No description provided for @lockedMotif.
  ///
  /// In en, this message translates to:
  /// **'Opens at level {number}'**
  String lockedMotif(int number);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get sound;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminder;

  /// No description provided for @reminderInfo.
  ///
  /// In en, this message translates to:
  /// **'At most one a day, at 19:00'**
  String get reminderInfo;

  /// No description provided for @reminderBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Tulipa. You can turn them on in your phone’s settings.'**
  String get reminderBlocked;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily puzzle is waiting'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'A calm break with a few tiles?'**
  String get reminderBody;

  /// No description provided for @reminderChannel.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminderChannel;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get languageSystem;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {number}'**
  String version(String number);

  /// No description provided for @hardLevel.
  ///
  /// In en, this message translates to:
  /// **'Hard level'**
  String get hardLevel;

  /// No description provided for @wonHard.
  ///
  /// In en, this message translates to:
  /// **'You beat a hard level!'**
  String get wonHard;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @supportNotOpened.
  ///
  /// In en, this message translates to:
  /// **'The page could not be opened. You can find it at {address}.'**
  String supportNotOpened(String address);

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @adChoices.
  ///
  /// In en, this message translates to:
  /// **'Ad consent'**
  String get adChoices;

  /// No description provided for @adChoicesNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'There is no ad consent to change in your region.'**
  String get adChoicesNotNeeded;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @undosLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String undosLeft(int count);

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @shuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffle;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'watch an ad'**
  String get watchAd;

  /// No description provided for @needsInternet.
  ///
  /// In en, this message translates to:
  /// **'needs internet'**
  String get needsInternet;

  /// No description provided for @noAdNow.
  ///
  /// In en, this message translates to:
  /// **'No ad right now'**
  String get noAdNow;

  /// No description provided for @adLoading.
  ///
  /// In en, this message translates to:
  /// **'getting ready'**
  String get adLoading;

  /// No description provided for @hintShuffleInstead.
  ///
  /// In en, this message translates to:
  /// **'There is no way to win from here. Try a shuffle.'**
  String get hintShuffleInstead;

  /// No description provided for @hintStuck.
  ///
  /// In en, this message translates to:
  /// **'There is no way to win from here. Undo or start over.'**
  String get hintStuck;

  /// No description provided for @shuffleUseless.
  ///
  /// In en, this message translates to:
  /// **'A shuffle cannot help here.'**
  String get shuffleUseless;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get resume;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get restart;

  /// No description provided for @restartQuestion.
  ///
  /// In en, this message translates to:
  /// **'Start over now?'**
  String get restartQuestion;

  /// No description provided for @restartInfo.
  ///
  /// In en, this message translates to:
  /// **'Your moves so far will be lost.'**
  String get restartInfo;

  /// No description provided for @restartCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get restartCancel;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @won.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get won;

  /// No description provided for @levelDone.
  ///
  /// In en, this message translates to:
  /// **'Level {number} complete'**
  String levelDone(int number);

  /// No description provided for @dailyWon.
  ///
  /// In en, this message translates to:
  /// **'You solved today’s puzzle'**
  String get dailyWon;

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get nextLevel;

  /// No description provided for @lost.
  ///
  /// In en, this message translates to:
  /// **'All 7 places are full'**
  String get lost;

  /// No description provided for @lostInfo.
  ///
  /// In en, this message translates to:
  /// **'Set 3 tiles aside and go on, or start over.'**
  String get lostInfo;

  /// No description provided for @lostNoContinue.
  ///
  /// In en, this message translates to:
  /// **'Try again, there is always a way to win.'**
  String get lostNoContinue;

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueGame;

  /// No description provided for @continueReward.
  ///
  /// In en, this message translates to:
  /// **'watch an ad, 3 tiles go aside'**
  String get continueReward;

  /// No description provided for @newMotif.
  ///
  /// In en, this message translates to:
  /// **'New motif'**
  String get newMotif;

  /// No description provided for @firstMotifs.
  ///
  /// In en, this message translates to:
  /// **'Your first motifs'**
  String get firstMotifs;

  /// No description provided for @addedToCollection.
  ///
  /// In en, this message translates to:
  /// **'Added to your collection'**
  String get addedToCollection;

  /// No description provided for @coveredTile.
  ///
  /// In en, this message translates to:
  /// **'{motif}, covered'**
  String coveredTile(String motif);

  /// No description provided for @motifTulip.
  ///
  /// In en, this message translates to:
  /// **'Tulip'**
  String get motifTulip;

  /// No description provided for @meaningTulip.
  ///
  /// In en, this message translates to:
  /// **'Oneness of God in Sufism'**
  String get meaningTulip;

  /// No description provided for @motifCarnation.
  ///
  /// In en, this message translates to:
  /// **'Carnation'**
  String get motifCarnation;

  /// No description provided for @meaningCarnation.
  ///
  /// In en, this message translates to:
  /// **'Life and renewal'**
  String get meaningCarnation;

  /// No description provided for @motifPomegranate.
  ///
  /// In en, this message translates to:
  /// **'Pomegranate'**
  String get motifPomegranate;

  /// No description provided for @meaningPomegranate.
  ///
  /// In en, this message translates to:
  /// **'Plenty, abundance, fertility'**
  String get meaningPomegranate;

  /// No description provided for @motifCypress.
  ///
  /// In en, this message translates to:
  /// **'Cypress'**
  String get motifCypress;

  /// No description provided for @meaningCypress.
  ///
  /// In en, this message translates to:
  /// **'Immortality, patience'**
  String get meaningCypress;

  /// No description provided for @motifCintamani.
  ///
  /// In en, this message translates to:
  /// **'Çintemani'**
  String get motifCintamani;

  /// No description provided for @meaningCintamani.
  ///
  /// In en, this message translates to:
  /// **'Power, strength, sovereignty'**
  String get meaningCintamani;

  /// No description provided for @motifRosette.
  ///
  /// In en, this message translates to:
  /// **'Penç'**
  String get motifRosette;

  /// No description provided for @meaningRosette.
  ///
  /// In en, this message translates to:
  /// **'A flower seen from above'**
  String get meaningRosette;

  /// No description provided for @motifSazLeaf.
  ///
  /// In en, this message translates to:
  /// **'Saz leaf'**
  String get motifSazLeaf;

  /// No description provided for @meaningSazLeaf.
  ///
  /// In en, this message translates to:
  /// **'A curved leaf of Ottoman art'**
  String get meaningSazLeaf;

  /// No description provided for @motifSeljukStar.
  ///
  /// In en, this message translates to:
  /// **'Seljuk star'**
  String get motifSeljukStar;

  /// No description provided for @meaningSeljukStar.
  ///
  /// In en, this message translates to:
  /// **'The star of Seljuk tiles'**
  String get meaningSeljukStar;

  /// No description provided for @motifHandsOnHips.
  ///
  /// In en, this message translates to:
  /// **'Elibelinde (hands on hips)'**
  String get motifHandsOnHips;

  /// No description provided for @meaningHandsOnHips.
  ///
  /// In en, this message translates to:
  /// **'Motherhood, abundance'**
  String get meaningHandsOnHips;

  /// No description provided for @motifRamsHorn.
  ///
  /// In en, this message translates to:
  /// **'Ram’s horn'**
  String get motifRamsHorn;

  /// No description provided for @meaningRamsHorn.
  ///
  /// In en, this message translates to:
  /// **'Power, manhood, abundance'**
  String get meaningRamsHorn;

  /// No description provided for @motifEye.
  ///
  /// In en, this message translates to:
  /// **'Eye'**
  String get motifEye;

  /// No description provided for @meaningEye.
  ///
  /// In en, this message translates to:
  /// **'Protection from the evil eye'**
  String get meaningEye;

  /// No description provided for @motifBurr.
  ///
  /// In en, this message translates to:
  /// **'Burdock'**
  String get motifBurr;

  /// No description provided for @meaningBurr.
  ///
  /// In en, this message translates to:
  /// **'Protection and plenty'**
  String get meaningBurr;

  /// No description provided for @motifAmulet.
  ///
  /// In en, this message translates to:
  /// **'Amulet'**
  String get motifAmulet;

  /// No description provided for @meaningAmulet.
  ///
  /// In en, this message translates to:
  /// **'Protection, luck'**
  String get meaningAmulet;

  /// No description provided for @motifRunningWater.
  ///
  /// In en, this message translates to:
  /// **'Running water'**
  String get motifRunningWater;

  /// No description provided for @meaningRunningWater.
  ///
  /// In en, this message translates to:
  /// **'Water and life'**
  String get meaningRunningWater;

  /// No description provided for @motifTreeOfLife.
  ///
  /// In en, this message translates to:
  /// **'Tree of life'**
  String get motifTreeOfLife;

  /// No description provided for @meaningTreeOfLife.
  ///
  /// In en, this message translates to:
  /// **'Immortality'**
  String get meaningTreeOfLife;

  /// No description provided for @motifBird.
  ///
  /// In en, this message translates to:
  /// **'Bird'**
  String get motifBird;

  /// No description provided for @meaningBird.
  ///
  /// In en, this message translates to:
  /// **'Luck, happiness, power'**
  String get meaningBird;

  /// No description provided for @lessonTap.
  ///
  /// In en, this message translates to:
  /// **'Tap the glowing tiles'**
  String get lessonTap;

  /// No description provided for @lessonMatch.
  ///
  /// In en, this message translates to:
  /// **'Three of the same disappear'**
  String get lessonMatch;

  /// No description provided for @lessonFull.
  ///
  /// In en, this message translates to:
  /// **'If all 7 places fill up, you lose'**
  String get lessonFull;

  /// No description provided for @coveredTip.
  ///
  /// In en, this message translates to:
  /// **'Take the tile on top of it first.'**
  String get coveredTip;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get free;

  /// No description provided for @undoNeedsTile.
  ///
  /// In en, this message translates to:
  /// **'pick a tile first'**
  String get undoNeedsTile;

  /// No description provided for @undoNotAfterMatch.
  ///
  /// In en, this message translates to:
  /// **'a match stays'**
  String get undoNotAfterMatch;

  /// No description provided for @noUndosLeft.
  ///
  /// In en, this message translates to:
  /// **'none left'**
  String get noUndosLeft;

  /// No description provided for @goOn.
  ///
  /// In en, this message translates to:
  /// **'Go on'**
  String get goOn;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @reminderOffer.
  ///
  /// In en, this message translates to:
  /// **'Shall I remind you tomorrow?'**
  String get reminderOffer;

  /// No description provided for @reminderYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, remind me'**
  String get reminderYes;

  /// No description provided for @reminderNo.
  ///
  /// In en, this message translates to:
  /// **'No, thanks'**
  String get reminderNo;

  /// No description provided for @reminderTitleEarly.
  ///
  /// In en, this message translates to:
  /// **'Your tiles are waiting'**
  String get reminderTitleEarly;

  /// No description provided for @storyTulip.
  ///
  /// In en, this message translates to:
  /// **'In Ottoman script, the word for tulip has the same letters as Allah. That made it a holy flower, loved on tiles, mosques and fabrics.'**
  String get storyTulip;

  /// No description provided for @storyCarnation.
  ///
  /// In en, this message translates to:
  /// **'It blooms for a long time, so it was thought to show the power and renewal of life. İznik potters often drew it with tulips, roses and hyacinths.'**
  String get storyCarnation;

  /// No description provided for @storyPomegranate.
  ///
  /// In en, this message translates to:
  /// **'One fruit carries many seeds. In weaving it is read as a wish for plenty and for many children.'**
  String get storyPomegranate;

  /// No description provided for @storyCypress.
  ///
  /// In en, this message translates to:
  /// **'A tree that stays green all year and lives very long. Weavers also draw it as the tree of life.'**
  String get storyCypress;

  /// No description provided for @storyCintamani.
  ///
  /// In en, this message translates to:
  /// **'Three balls and a pair of wavy lines, seen on carpets and tiles. The name comes from a Sanskrit word for a jewel that grants wishes.'**
  String get storyCintamani;

  /// No description provided for @storyRosette.
  ///
  /// In en, this message translates to:
  /// **'An open flower, drawn simply and from above. It is common on tiles and in the decoration of old books.'**
  String get storyRosette;

  /// No description provided for @storySazLeaf.
  ///
  /// In en, this message translates to:
  /// **'It comes from the saz style of 16th-century Ottoman art: a long, curved leaf with teeth like a saw.'**
  String get storySazLeaf;

  /// No description provided for @storySeljukStar.
  ///
  /// In en, this message translates to:
  /// **'Seljuk palaces were covered with star-shaped tiles. At Kubadabad Palace, turquoise crosses fill the space between the stars.'**
  String get storySeljukStar;

  /// No description provided for @storyHandsOnHips.
  ///
  /// In en, this message translates to:
  /// **'A woman standing with her hands on her hips. On kilims she stands for motherhood and fertility, often together with the ram’s horn.'**
  String get storyHandsOnHips;

  /// No description provided for @storyRamsHorn.
  ///
  /// In en, this message translates to:
  /// **'Taken from the curled horns of a ram, a sign of power and manhood. Joined with hands on hips, it stands for fertility.'**
  String get storyRamsHorn;

  /// No description provided for @storyEye.
  ///
  /// In en, this message translates to:
  /// **'People believed that an eye could turn away an evil look. Weavers put it on kilims to keep their family safe.'**
  String get storyEye;

  /// No description provided for @storyBurr.
  ///
  /// In en, this message translates to:
  /// **'A prickly plant that sticks to everything. It is believed to keep the evil eye away, and with many flowers it stands for plenty.'**
  String get storyBurr;

  /// No description provided for @storyAmulet.
  ///
  /// In en, this message translates to:
  /// **'A prayer folded into a triangle of cloth. For the weaver this was not a picture but a real amulet that protects.'**
  String get storyAmulet;

  /// No description provided for @storyRunningWater.
  ///
  /// In en, this message translates to:
  /// **'It shows flowing water. Fresh water was vital for nomad families, so it is found on many kilims.'**
  String get storyRunningWater;

  /// No description provided for @storyTreeOfLife.
  ///
  /// In en, this message translates to:
  /// **'It carries the wish for immortality. It can be drawn as different plants, such as a cypress, a pomegranate, an oak or a vine.'**
  String get storyTreeOfLife;

  /// No description provided for @storyBird.
  ///
  /// In en, this message translates to:
  /// **'Doves and nightingales meant good luck, owls and ravens bad luck. A bird can also stand for news that is awaited.'**
  String get storyBird;

  /// No description provided for @dailyLocked.
  ///
  /// In en, this message translates to:
  /// **'Opens after level {number}'**
  String dailyLocked(int number);

  /// No description provided for @goalMotif.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{A new motif in the next level} =1{1 level to a new motif} other{{count} levels to a new motif}}'**
  String goalMotif(int count);

  /// No description provided for @goalColor.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{The color changes in the next level} =1{1 level until the color changes} other{{count} levels until the color changes}}'**
  String goalColor(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

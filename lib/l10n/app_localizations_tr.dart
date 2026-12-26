// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Tulipa';

  @override
  String get play => 'Oyna';

  @override
  String level(int number) {
    return 'Bölüm $number';
  }

  @override
  String get dailyPuzzle => 'Günlük bulmaca';

  @override
  String get dailyReady => 'Bugünün bulmacası hazır';

  @override
  String get dailyDone => 'Tamam. Yenisi yarın gelecek';

  @override
  String dailyStreak(int count) {
    return '$count gün üst üste';
  }

  @override
  String get collection => 'Koleksiyon';

  @override
  String collectionProgress(int count, int total) {
    return '$total motiften $count tanesi';
  }

  @override
  String lockedMotif(int number) {
    return '$number. bölümde açılır';
  }

  @override
  String get settings => 'Ayarlar';

  @override
  String get music => 'Müzik';

  @override
  String get sound => 'Ses efektleri';

  @override
  String get vibration => 'Titreşim';

  @override
  String get reminder => 'Günlük hatırlatma';

  @override
  String get reminderInfo => 'Günde en fazla bir kez, 19.00’da';

  @override
  String get reminderBlocked =>
      'Tulipa için bildirimler kapalı. Telefonunun ayarlarından açabilirsin.';

  @override
  String get reminderTitle => 'Günlük bulmacan seni bekliyor';

  @override
  String get reminderBody => 'Birkaç taşla sakin bir mola?';

  @override
  String get reminderChannel => 'Günlük hatırlatma';

  @override
  String get language => 'Dil';

  @override
  String get languageSystem => 'Telefonla aynı';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get adChoices => 'Reklam izni';

  @override
  String get adChoicesNotNeeded =>
      'Bulunduğun bölgede değiştirilecek bir reklam izni yok.';

  @override
  String get undo => 'Geri al';

  @override
  String undosLeft(int count) {
    return '$count hak';
  }

  @override
  String get hint => 'İpucu';

  @override
  String get shuffle => 'Karıştır';

  @override
  String get watchAd => 'reklam izle';

  @override
  String get needsInternet => 'internet gerekli';

  @override
  String get noAdNow => 'Şu an reklam yok';

  @override
  String get adLoading => 'hazırlanıyor';

  @override
  String get hintShuffleInstead =>
      'Buradan kazanmanın yolu kalmadı. Karıştırmayı dene.';

  @override
  String get hintStuck =>
      'Buradan kazanmanın yolu kalmadı. Geri al ya da baştan başla.';

  @override
  String get shuffleUseless => 'Karıştırmak burada işe yaramaz.';

  @override
  String get pause => 'Duraklat';

  @override
  String get paused => 'Duraklatıldı';

  @override
  String get resume => 'Oyuna dön';

  @override
  String get restart => 'Baştan başla';

  @override
  String get home => 'Ana ekran';

  @override
  String get back => 'Geri';

  @override
  String get won => 'Tebrikler!';

  @override
  String levelDone(int number) {
    return '$number. bölüm tamam';
  }

  @override
  String get dailyWon => 'Bugünün bulmacasını çözdün';

  @override
  String get nextLevel => 'Sonraki bölüm';

  @override
  String get lost => 'Çubuk doldu';

  @override
  String get lostInfo => '3 taşı kenara alıp sürdür ya da baştan başla.';

  @override
  String get lostNoContinue => 'Yeniden dene, kazanmanın bir yolu hep var.';

  @override
  String get continueGame => 'Devam et';

  @override
  String get continueReward => 'reklam izle, 3 taş kenara';

  @override
  String get newMotif => 'Yeni motif';

  @override
  String get firstMotifs => 'İlk motiflerin';

  @override
  String get addedToCollection => 'Koleksiyonuna eklendi';

  @override
  String coveredTile(String motif) {
    return '$motif, kapalı';
  }

  @override
  String get motifTulip => 'Lale';

  @override
  String get meaningTulip => 'Tasavvufta Allah’ın birliği';

  @override
  String get motifCarnation => 'Karanfil';

  @override
  String get meaningCarnation => 'Yaşam ve yenilenme';

  @override
  String get motifPomegranate => 'Nar';

  @override
  String get meaningPomegranate => 'Bolluk, bereket, doğurganlık';

  @override
  String get motifCypress => 'Servi';

  @override
  String get meaningCypress => 'Ölümsüzlük, sabır';

  @override
  String get motifCintamani => 'Çintemani';

  @override
  String get meaningCintamani => 'Güç, kuvvet, saltanat';

  @override
  String get motifRosette => 'Penç';

  @override
  String get meaningRosette => 'Çiçeğin tepeden görünüşü';

  @override
  String get motifSazLeaf => 'Hançer yaprağı';

  @override
  String get meaningSazLeaf => 'Süsleme yaprağı';

  @override
  String get motifSeljukStar => 'Selçuklu yıldızı';

  @override
  String get meaningSeljukStar => 'Geometrik süsleme';

  @override
  String get motifHandsOnHips => 'Elibelinde';

  @override
  String get meaningHandsOnHips => 'Annelik, bereket';

  @override
  String get motifRamsHorn => 'Koçboynuzu';

  @override
  String get meaningRamsHorn => 'Güç, erkeklik, bereket';

  @override
  String get motifEye => 'Göz';

  @override
  String get meaningEye => 'Nazardan korunma';

  @override
  String get motifBurr => 'Pıtrak';

  @override
  String get meaningBurr => 'Korunma ve bolluk';

  @override
  String get motifAmulet => 'Muska';

  @override
  String get meaningAmulet => 'Korunma, şans';

  @override
  String get motifRunningWater => 'Su yolu';

  @override
  String get meaningRunningWater => 'Su ve yaşam';

  @override
  String get motifTreeOfLife => 'Hayat ağacı';

  @override
  String get meaningTreeOfLife => 'Ölümsüzlük';

  @override
  String get motifBird => 'Kuş';

  @override
  String get meaningBird => 'Şans, mutluluk, güç';
}

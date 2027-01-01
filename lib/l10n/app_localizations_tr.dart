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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün üst üste',
      one: 'Seri başladı',
    );
    return '$_temp0';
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
  String version(String number) {
    return 'Sürüm $number';
  }

  @override
  String get hardLevel => 'Zor bölüm';

  @override
  String get wonHard => 'Zor bölümü geçtin!';

  @override
  String get support => 'Destek';

  @override
  String supportNotOpened(String address) {
    return 'Sayfa açılamadı. Adresi: $address';
  }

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
  String get restartQuestion => 'Baştan başlansın mı?';

  @override
  String get restartInfo => 'Şimdiye kadarki hamlelerin silinir.';

  @override
  String get restartCancel => 'Vazgeç';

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
  String get lost => '7 yer de doldu';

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
  String get meaningSazLeaf => 'Osmanlı süslemesinin kıvrık yaprağı';

  @override
  String get motifSeljukStar => 'Selçuklu yıldızı';

  @override
  String get meaningSeljukStar => 'Selçuklu çinilerinin yıldızı';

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

  @override
  String get lessonTap => 'Parlayan taşlara dokun';

  @override
  String get lessonMatch => 'Aynı üç taş silinir';

  @override
  String get lessonFull => '7 yer dolarsa kaybedersin';

  @override
  String get coveredTip => 'Önce üstündeki taşı kaldır.';

  @override
  String get free => 'ücretsiz';

  @override
  String get undoNeedsTile => 'önce taş al';

  @override
  String get undoNotAfterMatch => 'üçlü geri alınmaz';

  @override
  String get noUndosLeft => 'hak bitti';

  @override
  String get goOn => 'Devam';

  @override
  String get close => 'Kapat';

  @override
  String get reminderOffer => 'Yarın hatırlatayım mı?';

  @override
  String get reminderYes => 'Evet, hatırlat';

  @override
  String get reminderNo => 'Hayır';

  @override
  String get reminderTitleEarly => 'Taşların seni bekliyor';

  @override
  String get storyTulip =>
      'Osmanlı yazısında “lale”, Allah adıyla aynı harflerle yazılır. Bu yüzden kutsal sayılmış, çinilerde, camilerde ve kumaşlarda çok sevilmiştir.';

  @override
  String get storyCarnation =>
      'Uzun süre çiçekte kaldığı için yaşamın gücünü ve yenilenmesini anlattığı düşünülürdü. İznik çinilerinde çoğu kez lale, gül ve sümbülle birlikte çizilir.';

  @override
  String get storyPomegranate =>
      'Tek meyvesinde pek çok tane taşır. Dokumalarda bu yüzden bolluk ve çok çocuk dileği olarak okunur.';

  @override
  String get storyCypress =>
      'Yaz kış yeşil kalan, çok uzun yaşayan bir ağaçtır. Dokumalarda hayat ağacı olarak da çizilir.';

  @override
  String get storyCintamani =>
      'Üç yuvarlak ve bir çift dalgalı çizgiden oluşur, halılarda ve çinilerde görülür. Adı Sanskritçe “dilek taşı” anlamına gelen sözcükten gelir.';

  @override
  String get storyRosette =>
      'Açmış bir çiçeğin yukarıdan görünen, sadeleştirilmiş hâlidir. Çinilerde ve eski kitap süslemelerinde sık görülür.';

  @override
  String get storySazLeaf =>
      '16. yüzyıl Osmanlı süslemesindeki saz üslubundan gelir. Uzun, kıvrık ve kenarı testere gibi dişli bir yapraktır.';

  @override
  String get storySeljukStar =>
      'Selçuklu sarayları yıldız biçimli çinilerle kaplanırdı. Kubadabad Sarayı’nda yıldızların arasını turkuaz haçlar doldurur.';

  @override
  String get storyHandsOnHips =>
      'Elleri belinde duran bir kadını anlatır. Kilimlerde anneliğin ve bereketin simgesidir, çoğu kez koçboynuzuyla birlikte dokunur.';

  @override
  String get storyRamsHorn =>
      'Koçun kıvrık boynuzlarından gelir, güç ve erkeklik simgesidir. Elibelinde ile birleşince bereketi anlatır.';

  @override
  String get storyEye =>
      'Kötü bakışı yine bir gözün uzaklaştıracağına inanılırdı. Dokuyanlar ailelerini nazardan korumak için kilime işlerdi.';

  @override
  String get storyBurr =>
      'Her şeye yapışan dikenli bir bitkidir. Nazarı uzak tuttuğuna inanılır, çok çiçekli hâli bolluğu anlatır.';

  @override
  String get storyAmulet =>
      'Üçgen katlanmış bir beze dikilen duadan gelir. Dokuyan için bu bir resim değil, gerçekten koruyan bir muskaydı.';

  @override
  String get storyRunningWater =>
      'Akan suyu anlatır. Göçebe aileler için temiz su yaşam demekti, bu yüzden pek çok kilimde yer alır.';

  @override
  String get storyTreeOfLife =>
      'Ölümsüzlük dileğini taşır. Servi, nar, meşe ya da asma gibi farklı bitkilerle çizilebilir.';

  @override
  String get storyBird =>
      'Güvercin ve bülbül iyi şans, baykuş ve kuzgun uğursuzluk sayılırdı. Kuş, beklenen bir haberi de anlatabilir.';

  @override
  String dailyLocked(int number) {
    return '$number. bölümden sonra açılır';
  }

  @override
  String goalMotif(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yeni motife $count bölüm kaldı',
      zero: 'Sonraki bölümde yeni motif',
    );
    return '$_temp0';
  }

  @override
  String goalColor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Renk $count bölüm sonra değişecek',
      zero: 'Sonraki bölümde renk değişiyor',
    );
    return '$_temp0';
  }
}

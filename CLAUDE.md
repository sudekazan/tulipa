# Tulipa

Türk çini ve kilim motifli, süresiz ve cansız üçlü taş eşleştirme oyunu. Ücretsiz, tek geliri reklam. Hedef kitle yetişkinler. Önce iPhone, sonra Android. Diller: İngilizce ve Türkçe.

- Onaylı tasarım: `~/Downloads/tulipa-tasarim.pdf` (13 sayfa, 25.12.2026). Bu dosya onun özetidir. Yalnızca gereken sayfayı oku: motif anlamları ve çizimleri 5-8, ekran çizimi 10.
- Belgede yazmayan ya da çelişen bir şeyi tahmin etme, Sude'ye sor.
- Bundle ID: `com.sudekazan.tulipa`
- Mağaza adı: "Tulipa: Tile Match Puzzle" (EN), "Tulipa: Taş Eşleştirme" (TR)

## Durum
1-6. aşamaların kodu yazıldı, 7. aşamanın taslakları hazır. `PLAN.md`'nin 1-3. aşamaları yapıldı. 27.12.2026'da iPhone 11'de zorluk, sesler, karıştırma efekti, kaldığı yerden devam, test reklamları ve uçak modu onaylandı. Android'de derlenmedi. Yayın planı: `store/yayin-plani.md` (kabul edildi, 1. aşamanın kodu yazıldı, telefonda denenmedi). Açık işler GitHub Issues'ta, yayından önce gerekenler "iPhone 1.0" başlığında.

## Değişmez kurallar
- Tulipa adı, üçlü lale logosu ve 16 motifin çizimi kesin. Verilen SVG ve PNG dosyalarını olduğu gibi kullan, yeniden çizme.
- Satın alma, abonelik, jeton, banner, hesap, çevrimiçi sıralama, turnuva ve iPad sürümü yok.
- Her bölüm reklam izlemeden ve yardımcı kullanmadan bitirilebilir olmalı.
- Geliştirmede yalnızca Google'ın test reklam kimlikleri. Gerçek kimlikleri 7. aşamada Sude verir.
- Kod ve değişken adları İngilizce. Oyuncunun gördüğü her metin çeviri dosyalarında, İngilizce ve Türkçe.
- Her aşamada önce test, sonra kod.
- Aşama bitince ne yapıldığını ve nasıl deneneceğini kısaca Türkçe anlat, dur. Sude onaylamadan sıradaki aşamaya geçme.

## Oyun kuralları
- **Tahta:** Her taşın katmanı ve konumu var. Konum yarım taş adımlarıyla tutulur, bir taş 2×2 birim kaplar.
- **Kapalı taş:** Üst katmanlardan herhangi birinde, hem yatayda hem dikeyde 2 birimden yakın bir taş varsa kapalıdır. Koyu görünür, seçilemez. Dokununca sallanır, ilk seferinde sebebi yazar.
- **Çubuk:** 7 yuva. Yeni taş, aynı motif varsa onun yanına, yoksa sona girer. Üçüncü aynı taş gelince üçü hemen silinir.
- **Kazanma:** Tahtadaki ve çubuktaki bütün taşlar silinir.
- **Kaybetme:** Üçlü silme yapıldıktan sonra çubukta hâlâ 7 taş varsa. Yeniden başlamak için bekleme yok.
- **Geri al:** Ücretsiz, bölüm başına 3 kez. Son taşı eski yerine döndürür. Üçlü silinince geçmiş sıfırlanır, düğme yeni taş alınana kadar pasif kalır, hak harcanmaz. Pasifken sebebini yazar. Kaybedince çalışmaz.
- **İpucu (ödüllü reklam, oyundaki ilk ipucu ücretsiz):** O anki durumu çözen sıradaki taşı parlatır. Durum çözülemiyorsa reklam açmadan karıştırma önerir.
- **Karıştır (ödüllü reklam):** Yalnızca tahtadaki motifler değişir, çubuk ve bekleme alanı aynı kalır. Sonuç çözülebilir olmalı. Çubukta 6 farklı motif varsa karıştırmak kurtaramaz, `canShuffle` bunu reklamdan önce bildirir.
- **Devam et (ödüllü reklam, bölüm başına 1 kez):** Çubuk dolunca son 3 taş bekleme alanına geçer, oyuncu oradan yine çubuğa alabilir. Geri al geçmişi sıfırlanır.

## Bölümler
| Bölüm | Farklı motif | Katman | Taş |
|---|---|---|---|
| 1-5 | 6 | 2 | 18-27 |
| 6-30 | 9-10 | 3 | 36-54 |
| 31-70 | 9-10 | 4 | 54-72 |
| 71-100 | 10-11 | 4 | 75-96 |
| 101+ | 9-11'den 12-14'e | 4 | her 10 bölümde 60'tan 96'ya |

- **Üretici:** Dolu tahtayı açık taşları tek tek kaldırarak boşaltır, motifleri bu sıraya göre üçer dağıtır. Bu sırada çubuk hiç dolmaz: 1-70'te en fazla 4, 71-100'de en fazla 5 taş birikir. 101'den sonra eş taşları üst üste gizler (`hideMatches`): 101'de %40, her 10 bölümde 10 artar, 161'de %100 olup orada kalır.
- **Denge:** İlk 100 bölümün her biri için `tool/balance_levels.dart` birçok dağıtımdan hedef zorluğa en yakınını seçer, seçim `lib/game/level_variants.dart` içindedir. 20'den 100'e her 10. bölüm zor bölümdür (`isHardLevel`): başlıkta yazar, kazanınca altın yapraklı kutlama çıkar.
- Selçuklu yıldızı ile penç birbirine benzediği için aynı bölümde çıkmaz.
- Aynı bölüm numarası her telefonda aynı bölümü verir. Rastgelelik için uygulama içinde yazılmış sabit sayı üreteci kullan, `dart:math` `Random` kullanma.
- En az 12 tahta şablonu. İlk 100 bölüm önceden üretilip dosya olarak konur, sonrasını aynı üretici sürdürür.
- Günlük bulmaca tarihten üretilir, herkese aynıdır, sunucu yoktur. Üst üste gün sayısı görünür, gün kaçınca sıfırlanır. 5. bölüm bitince açılır, yalnızca 6. bölüme kadar açılan 10 motifi kullanır.

**Motiflerin açıldığı bölümler:** 1: lale, Selçuklu yıldızı, nar, koçboynuzu, göz, su yolu · 6: karanfil, çintemani, elibelinde, servi · 16: penç, hayat ağacı · 24: kuş · 31: muska · 40: hançer yaprağı · 55: pıtrak. Bölümdeki motif sayısı açılan motif sayısından azdır, yeni açılan motif o bölümde mutlaka çıkar. Yeni motif açılınca adını ve anlamını gösteren kart çıkar, koleksiyona eklenir.

## Reklamlar
- **Geçiş reklamı:** Yalnızca bölüm kazanılınca, kısa kutlamadan sonra ve "Sonraki bölüm" düğmesi görünmeden önce. İlk 5 bölümde yok, iki reklam arası en az 3 dakika. Yüklenmediyse sessizce atlanır. Reklam kapandığını bildirmezse oyun takılmaz (`ad_wait.dart`).
- **Puan isteme:** 15. bölümden sonraki ilk kazanmada bir kez, geçiş reklamının yerine.
- **Ödüllü reklam:** Yalnızca oyuncu düğmeye basınca. Ödül düğmede yazar, 3 dakikalık süreyi yeniden başlatır. Ödül yalnızca sağlayıcı ödül olayını bildirince verilir. İpucu ve karıştırmanın yapılabilir olduğu reklamdan önce kontrol edilir.
- Uygulama açılışında, bölüm ortasında ve kaybetme sonrasında kendiliğinden reklam çıkmaz.
- İnternet yoksa oyun çalışır, ödüllü düğme "internet gerekli" yazar. Reklam yüklenmediyse "Şu an reklam yok" yazar.
- Paket `google_mobile_ads` 9.x. Avrupa için reklam onayı, iPhone için takip izni ekranı gerekir.

## Ekranlar ve görünüm
- **Ana ekran:** Büyük "Oyna", bölüm numarası, günlük bulmaca, koleksiyon, ayarlar, sıradaki motife kalan bölüm. Harita yok.
- **Oyun:** Tahta, çubuk, bekleme alanı, geri al, ipucu, karıştır, duraklat.
- **Sonuç:** Kazanınca kutlama ve "Sonraki bölüm", kaybedince "Devam et" ve "Baştan başla".
- **Koleksiyon:** 16 kart, açılmamışlar gölge. Karta dokununca kısa hikâyesi açılır, metinler kaynaktan doğrulandı.
- **Ayarlar:** Müzik, ses, titreşim, bildirim, dil, destek, gizlilik ve reklam izni. Destek satırı siteyi tarayıcıda açar (`lib/services/support.dart`).
- **İlk açılış:** 1. bölümün içinde, parlayan 3 taş ve sırayla üç kısa cümleyle alıştırma.
- **His:** Taş çubuğa kayarak iner, üçlü silinirken kısa ses ve titreşim gelir. Karıştırınca taşlar ortada dönerek toplanır, ters dönüp yeni motiflerle yerine dağılır (`lib/widgets/shuffle_motion.dart`).
- **Bildirim:** Kapalı başlar, ilk günlük bulmacadan sonra bir kez teklif edilir, açılırsa günde en fazla bir hatırlatma.
- **Ses:** Sakin ney veya kanun müziği. Yalnızca ticari kullanıma uygun lisanslı sesler.

| Kullanım | Değer |
|---|---|
| Oyun zemini | `#12506A`, her 10 bölümde değişir: yeşil, mor, lacivert, kahve (`lib/app/backdrop.dart`) |
| Çubuk zemini | `#0B3A4E` |
| Taş yüzü / kenarı | `#FFFAEE` / `#D3C3A4` |
| Ödüllü reklam düğmesi | `#DB9A2A` |
| Logo ve başlık kırmızısı | `#A62B22` |
| Başlık yazısı / diğer yazılar | Lora Bold / Poppins |

## Teknik yapı
Flutter; ayrı oyun motoru ve sunucu yok, ilerleme telefonda saklanır. Parçalar:
- **Oyun kuralları:** `lib/game/`, ekrandan bağımsız saf Dart, testleri `test/game/`. `game_state.dart` hamleler, `shuffle.dart` karıştırma, `solver.dart` çözücü ve ipucu, `seeded_random.dart` sabit sayı üreteci (dizisi değişirse yayındaki bölümler değişir).
- **Bölüm üretici:** `lib/game/` içinde. `level_spec.dart` zorluk ve motif açılışı, `board_layout.dart` 14 tahta şekli (en fazla 7×8 taş), `motif_dealer.dart` motif dağıtımı, `level_generator.dart` bölüm ve günlük bulmaca, `level_pack.dart` dosya okuma. Taşlar kimlik sırasıyla (0, 1, 2…) alınınca bölüm kazanılır.
- **İlk 100 bölüm:** `assets/levels/levels.json`. Üretici bilerek değişirse `dart run tool/generate_levels.dart` ile yenile. Yayından sonra üretici değişmez, yoksa oyuncuların bölümleri değişir.
- **Ekranlar:** `lib/screens/`, parçaları `lib/widgets/`. `game_board.dart` tahta, bekleme alanı ve çubuğu tek yığında çizer, taşlar bu yüzden kayarak gider. Metinler `lib/l10n/*.arb`, değişince `flutter gen-l10n`.
- **Oyun yönetimi ve kayıt:** `lib/app/`. `game_controller.dart` her hamlede kaydeder, `progress.dart` bölüm ve günlük seri, `services.dart` ekranların ortak servisleri.
- **Reklam katmanı:** `lib/services/`. `ad_policy.dart` 3 dakika ve ilk 5 bölüm kuralı, `google_ads.dart` izinler ve reklamlar (test kimlikleri burada).
- **Ses, titreşim, hatırlatma, ölçüm:** `lib/services/`. Sesleri `dart run tool/generate_sounds.dart` üretir, dış kayıt yok.
- **Ekran resimleri:** `flutter test tool/store_screenshots.dart` simülatörsüz çizer. iOS Simulator açma, bilgisayarı yoruyor.

Ölçüm: bölüm başlama, kazanma, kaybetme, baştan başlama, geçiş ve ödüllü reklam. Kişiyi tanımlayan veri toplanmaz. Aptabase yalnızca `--dart-define=APTABASE_KEY=...` ile derlenince çalışır, yoksa hiçbir yere veri gitmez. Anahtar koda yazılmaz.

Sürüm numarası `pubspec.yaml` ile `lib/app/version.dart` içinde aynı olmalı, test bunu denetler.

## Aşamalar
| # | Aşama | Bitti sayılması için |
|---|---|---|
| 1 | Oyun kuralları, ekransız | Her oyun kuralı bir testle doğrulanır |
| 2 | Bölüm üretici ve çözücü | 100 bölümün tamamı testte yardımsız çözülür |
| 3 | Oyun ekranı | 1-10. bölümler iPhone'da baştan sona oynanır |
| 4 | Diğer ekranlar, iki dil, kayıt | Kapatıp açınca oyun kaldığı yerden sürer |
| 5 | Reklamlar (test kimlikleriyle) | Bütün reklam kuralları, internetsiz durum dahil denenir |
| 6 | Müzik, ses, titreşim, bildirim, ölçüm | Eski ve küçük ekranlı iPhone'da da akıcı çalışır |
| 7 | Yayın: simge, mağaza görselleri, açıklamalar, gizlilik politikası, app-ads.txt, TestFlight | App Store incelemesine gönderilmeye hazırdır |

## Açık sorular (sırası gelince Sude'ye sor)
- Zorluğu Sude onayladı, yeni oyuncularla da denenecek. Basit deneme botu 1-5'i %98 kazanıyor, sonra oran 6'da %81'den 99'da %23'e düzenli iniyor, zor bölümlerde bunun yarısı. 161-200'ü %5 kazanıyor. Her taşı gören dikkatli bot 101-300'ü %96-100 kazanıyor. Bölüm seçici: `flutter run --release --dart-define=LEVEL_PICKER=true`, Ayarlar'ın altında.
- **Yayından önce, Sude yapacak:** AdMob ödeme hesabı (olmazsa AppLovin gibi başka bir ağ), Tulipa adının TÜRKPATENT kontrolü (App Store Connect kaydı 31.12.2026'da açıldı).

## Son kararlar
- 26.12.2026: Bundle ID `com.sudekazan.tulipa`.
- 26.12.2026: Üçlü silinince geri al geçmişi sıfırlanır, düğme yeni taş alınana kadar pasif kalır, hak harcanmaz.
- 26.12.2026: "Devam et"ten sonra da geri al geçmişi sıfırlanır, düğme yeni taş alınana kadar pasif kalır.
- 26.12.2026: Git deposu `https://github.com/sudekazan/tulipa.git`.
- 26.12.2026: Depo herkese açık kalıyor, CLAUDE.md de içinde. Her push'tan önce yine sorulur.
- 26.12.2026: Günlük bulmaca hep 6-30. bölümler zorluğunda (3 katman, 36-54 taş). Koleksiyon kartları yalnızca bölümlerle açılır.
- 26.12.2026: 100. bölümden sonra zorluk dalgalı: her 10 bölümde 60 taştan 96'ya tırmanır, sonra yeniden başlar.
- 27.12.2026: `PLAN.md`'deki yedi öneri kabul edildi: yazılı alıştırma, ücretsiz ilk ipucu, günlüğün 5. bölümden sonra açılması, günlükte 10 motif, yumuşak zorluk, değişen zemin, 8 yeni motif. 7 yuva kaldı.
- 27.12.2026: Zemin renklerini ve motif hikâyelerini Claude yazdı, Sude değiştirebilir.
- 27.12.2026: Sude 77 ve 100'ü telefonda oynadı, kolay buldu. 101'den sonrası kademeli zorlaştırıldı, ilk 100 bölüm aynı kaldı. 170'i zor buldu, öyle olması gerektiğini söyledi: zorluk böyle kalıyor.
- 27.12.2026: `store/yayin-plani.md`'deki 10 öneri kabul edildi: ilk 100 bölüm dengelendi, yıldız ile penç ayrıldı, ölçüm Aptabase, puan bir kez istenir, 8 yeni motif güncellemeye kaldı, site Firebase Hosting'de, sürüm 1.0.0, Çin ve Vietnam dışında bütün ülkeler, 1.0'da satın alma yok.
- 27.12.2026: Alıştırma "7 yer dolarsa kaybedersin" der, üçlüden sonra Geri al "üçlü geri alınmaz" yazar, duraklat menüsünde müzik ve ses anahtarı var, "Baştan başla" hamle varsa sorar.
- 29.12.2026: Kapsam donduruldu. 1.0'a kadar yeni özellik eklenmez, açık işler GitHub Issues'ta tutulur.
- 31.12.2026: Site Firebase yerine Sude'nin sunucusunda: tanıtım ve gizlilik `tulipa.sudenurkazan.com.tr` (`sudekazan` reposunun `tulipa/` klasörü), destek `sudenurkazan.com.tr`. `assets/legal` değişirse sitedeki sayfalar da değişir.

Aşağıdakileri Sude "sorma, bitir" deyince Claude seçti, Sude değiştirebilir (26.12.2026):
- Motifler tasarım PDF'indeki kayıpsız resimlerden saydam PNG olarak alındı, SVG bulunamadı. Simge 300 pikselden büyütüldü.
- Bölüm 12 çizimi örnek sayıldı, motifler açılış tablosuna göre çıkar.
- Günlük bulmacadan sonra geçiş reklamı yok. Seri, bulmaca bitirilince artar. Biten bulmaca aynı gün yeniden oynanmaz.
- 1. bölümde reklam düğmeleri yok. Reklam ve takip izni 2. bölümde sorulur. İlk 6 motifin kartı 1. bölüm kazanılınca çıkar.
- Çözücü sonuç veremezse ipucu, çözüm yokmuş gibi davranır ve reklam açmaz.
- Hatırlatma saat 19.00'da. Uygulama açılmazsa 7 gün sonra susar.
- Telefonun sessiz anahtarı oyunu da susturur, oyuncunun kendi müziği kesilmez.

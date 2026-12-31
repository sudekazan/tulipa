# Tulipa yayın planı (iPhone, 1.0)

27.12.2026. **Durum: 10 öneri kabul edildi. 1. aşamanın kodu yazıldı, telefonda denenmedi.** `yayin-listesi.md` yerine bu dosya kullanılır.

İşlerin yanında kimin yapacağı yazar: **[C]** Claude, **[S]** Sude. Tırnak içindeki metinler öneridir.

## Sıra

| Aşama | Ne olacak | Neyi bekler |
|---|---|---|
| 0 | Kararlar | Hiçbir şeyi |
| 1 | Oyunu tamamla | Kararları |
| 2 | Hesaplar, site ve App Store Connect kaydı | Hiçbir şeyi, 1 ile aynı anda yürür |
| 3 | Test reklamlı sürüm ve gerçek oyuncular | 1 |
| 4 | App Store Connect sayfasını doldur | 2 |
| 5 | Gerçek reklam kimlikleri ve son sürüm | 2, 3 |
| 6 | İncelemeye gönder | 4, 5 |
| 7 | Yayından sonraki ilk günler | Apple'ın onayını |

## Aşama 0: Kararlar [S]

| # | Karar | Öneri | Neden |
|---|---|---|---|
| K1 | İlk 100 bölüm yeniden dengelensin mi? | Evet | Yayından sonra bölümler değiştirilemez |
| K2 | Yıldız ile penç aynı bölümde çıksın mı? | Hayır | İkisi de mavi ve çiçeğe benziyor, 41 bölümde birlikteler |
| K3 | Ölçüm servisi | Aptabase | Kişisel veri toplamadığını söylüyor, ayda 20.000 olaya kadar ücretsiz. Yeni paket gerekir |
| K4 | Mağaza puanı istensin mi? | Evet, 15. bölüm kazanılınca bir kez | `in_app_review` paketi gerekir. Pencerenin çıkıp çıkmayacağına Apple karar verir |
| K5 | 8 yeni motif beklensin mi? | Hayır, güncellemeyle gelsin | Çizimler yayını geciktirmesin. Sonradan yalnızca 100. bölümden sonrasına girer |
| K6 | Site nerede dursun? | Firebase Hosting | `app-ads.txt` sitenin kökünde olmalı. Google bu iş için Firebase Hosting'i de öneriyor, GitHub Pages'te sorun yaşayan var |
| K7 | Destek için hangi iletişim bilgisi? | Sude verir | Apple destek sayfasında gerçek iletişim bilgisi istiyor |
| K8 | Sürüm numarası | 1.0.0 | Şu an 0.1.0 |
| K9 | Hangi ülkeler? | Çin ve Vietnam dışında hepsi | Bu iki ülke oyunlardan ayrı onay ya da lisans istiyor |
| K10 | "Reklamı kaldır" satın alımı | 1.0'da yok | Şimdiki kural bu. Yayından sonra yorumlara göre yeniden bakılır |

## Aşama 1: Oyunu tamamla [C]

**Yapıldı (27.12.2026).** Eksik kalanlar:
- **[S]** 10, 20, 50 ve 100. bölümleri telefonda denemek.
- **[S]** Destek adresini vermek (K7). Ayarlar'daki destek bağlantısı ondan sonra eklenir.
- **[S]** Aptabase'de uygulama açıp anahtarı vermek. Anahtar olmadan ölçüm hiçbir yere veri göndermez.

### 1a. Küçük düzeltmeler
1. **Takılan reklam.** Reklam kapandığını bildirmezse oyun beklemeyi bırakır ve "Sonraki bölüm" düğmesi çıkar. Ödüllü reklamda düğmeler yeniden açılır, ödül yalnızca reklam ağı bildirirse verilir.
2. **Yanıltan yazı.** 55. bölümden sonra "Yeni renge X bölüm kaldı" yazıyor, ama beş renk 50. bölümde bitiyor. Renk daha önce görüldüyse yazı "Renk X bölüm sonra değişecek" olur.
3. **Ayarlar.** Destek bağlantısı ve sürüm numarası eklenir.
4. **Ölçüm (K3).** Bölüm sonu reklamları da sayılır, servis bağlanır, gizlilik metnine eklenir.
5. **Puan isteme (K4).** Kaybedince ya da reklamdan hemen sonra çıkmaz.

### 1b. İlk 100 bölüm (K1, K2)
Basit deneme botunun kazanma oranı. Bot oyuncu değildir, yalnızca bölümleri karşılaştırmaya yarar.

| Bölüm | Önceden | Hedef (ulaşıldı) | Zor bölümler |
|---|---|---|---|
| 1-5 | %94-100 | aynı kalır | yok |
| 6-10 | %32-75 | %70-80 | yok |
| 11-30 | %20-88 | %55-70 | 20, 30 |
| 31-50 | %23-70 | %45-55 | 40, 50 |
| 51-70 | %7-81 | %35-45 | 60, 70 |
| 71-90 | %5-50 | %28-35 | 80, 90 |
| 91-100 | %7-53 | %22-28 | 100 |

- Zor bölümlerde oran komşularının yaklaşık yarısı olur. Bölüm başında "Zor bölüm" yazar, kazanınca kutlama farklıdır.
- Her bölüm için birkaç aday üretilir, hedefe en yakın olan seçilir. Taş ve katman tablosu değişmez.
- 101. bölümden sonrasının zorluğu aynı kalır. Orada da yıldız ile penç ayrılır.
- Günlük bulmaca değişmez, penç zaten orada çıkmıyor.

**Bitti sayılması için:**
- Bütün bölümler testte yardımsız çözülür.
- Bot oranları hedef aralığındadır, ani iniş çıkış yoktur.
- Bütün testler geçer, iki dilde ve küçük ekranda taşma yoktur.
- Sude 10, 20, 50 ve 100'ü telefonda dener.

**Dikkat:** 1.0 yayımlanınca üretici kilitlenir.

## Aşama 2: Hesaplar ve site

### App Store Connect kaydı
**Yapıldı (31.12.2026):** 1-3. adımlar bitti. Bundle ID kaydedildi, uygulama kaydı açıldı, "Tulipa: Tile Match Puzzle" adı kabul edildi. 4-6. adımlar duruyor.

1. **[S]** Apple Developer > Identifiers: `com.sudekazan.tulipa` yoksa ekle.
2. **[S]** App Store Connect > Uygulamalar > + > Yeni uygulama:

| Alan | Değer |
|---|---|
| Platform | iOS |
| Ad | Tulipa: Tile Match Puzzle |
| Birincil dil | İngilizce (ABD) |
| Bundle ID | `com.sudekazan.tulipa` |
| SKU | `tulipa-ios` (sonradan değişmez, oyuncu görmez) |

3. **[S]** Ad doluysa dur, birlikte karar verelim.
4. **[S]** TÜRKPATENT'te "Tulipa" adını ara.
5. **[S]** Business bölümünde bekleyen sözleşme ya da uyarı var mı bak.
6. **[S]** AB için DSA (satıcı) durumunu Tulipa için de kontrol et. Apple, reklam gelirini satıcı sayılma ölçütlerinden biri olarak sayıyor. Satıcıysan adres, telefon ve e-posta AB mağazasında görünür. Karar senin, Apple ya da ben veremeyiz.

### AdMob [S]
1. Tulipa'yı iPhone uygulaması olarak ekle. Mağaza bağlantısı yayından sonra eklenecek.
2. Bir geçiş, bir ödüllü reklam birimi oluştur. Üç kimliği bana ver: uygulama, geçiş, ödüllü.
3. Gizlilik ve mesajlaşma: Avrupa izin mesajını Tulipa için oluşturup yayınla.
4. Ödeme bilgilerinde uyarı var mı bak.

### Site
**Yapıldı (31.12.2026):** Site Firebase yerine Sude'nin kendi sunucusunda. Sayfalar `sudekazan` reposunun `tulipa/` klasöründe, destek kişisel sitede. Eksik olan yalnızca Cloudflare'deki `tulipa` DNS kaydı.

1. **[C]** Üç sayfa hazırlar: tanıtım, gizlilik politikası, destek. İngilizce ve Türkçe. Gizlilik metni `assets/legal` ile aynı olur.
2. **[S]** `app-ads.txt` satırını AdMob'dan kopyalar.
3. **[C]** Sude onaylayınca yayına koyar, adresleri tek tek açıp kontrol eder.

**Bitti sayılması için:** Kayıt açık, üç AdMob kimliği hazır, üç sayfa ve `app-ads.txt` internette açılıyor.

## Aşama 3: Gerçek oyuncular

Bu sürümde test reklamları kalır. Deneyenler gerçek reklamlara dokunursa AdMob hesabı zarar görebilir.

1. **[C]** Sürümü hazırlar (`flutter build ipa`), bölüm seçicinin kapalı olduğunu kontrol eder.
2. **[S]** TestFlight'a yüklemeyi onaylar.
3. **[S]** En az 3 kişiye oynatır: biri 50 yaş üstü, biri benzer oyun oynayan. Dışarıdan davet edilenler için Apple ilk sürümü ayrıca inceler.
4. **[S]** Yardım etmez, şunları not alır:
   - 5. bölümü yardımsız geçti mi?
   - Nerede durdu, neyi yanlış anladı?
   - 6-10 arasında bıraktı mı?
   - Reklamlardan sonra devam etti mi?
5. **[S]** Küçük ekranlı ya da eski bir iPhone'da da dener.
6. **[C]** Çıkan sorunları düzeltir.

**Bitti sayılması için:** Üç kişi de yardımsız 5. bölümü geçti, oyunu durduran hata kalmadı.

## Aşama 4: App Store Connect sayfası

### Metinler
`magaza-metinleri.md` içinde. Ad, alt başlık, anahtar kelimeler, açıklama ve tanıtım metni 31.12.2026'da iki dilde girildi. Sürüm 1.0.0 ve elle yayımlama da ayarlandı.

| Alan | İngilizce | Türkçe | Kim |
|---|---|---|---|
| Ad (30) | 25 karakter | 22 karakter | hazır |
| Alt başlık (30) | 28 | 29 | hazır |
| Anahtar kelimeler (100) | 88 | 86 | hazır |
| Açıklama | hazır | hazır | Zor bölümler eklendi (29.12.2026) |
| Tanıtım metni (isteğe bağlı) | hazır | hazır | girildi |
| Destek adresi | `https://sudenurkazan.com.tr` | aynı | girildi |
| Pazarlama adresi | `https://tulipa.sudenurkazan.com.tr/` | aynı alan adı, `/tr.html` | girildi |
| Gizlilik adresi | `https://sudenurkazan.com.tr/tulipa/privacy.html` | `/tulipa/gizlilik.html` | girildi |
| Telif | "2026 Sude Kazan" | aynı | girildi |

**Pazarlama adresini boş bırakma:** AdMob `app-ads.txt` dosyasını bu adresten bulur. İki dilde de alan adı aynı olmalı.

### Görseller
- **[C]** Ekranlar değişince yeniden çizilir: `flutter test tool/store_screenshots.dart`. Boyut 1320 × 2868, Apple'ın 6,9 inç ölçüsüne uyuyor.
- **[C]** Resimlerdeki saydamlık kanalı kaldırıldı, çizen araç da artık eklemiyor. (29.12.2026)
- **[C]** Başlıklı görseller `store/appstore` içinde, 31.12.2026'da iki dilde yüklendi. Yenilenirse `asc.py` ile yüklenir: önce `--dry-run`, dosya deseni `[0-9]-*.png`.
- **[S]** 1024 piksellik asıl simge varsa verir. Şimdiki, 300 pikselden büyütüldü.

### Genel bilgiler [S]

| Alan | Önerilen cevap |
|---|---|
| Kategori | Oyunlar > Bulmaca, ikinci: Masa oyunları (girildi) |
| Fiyat | Ücretsiz |
| Ülkeler | K9 |
| İçerik hakları | Motif çizimlerinin hakları sendeyse "üçüncü taraf içerik yok" |
| Dijital ürünler anketi | Görünürse: satılan dijital ürün yok |
| Şifreleme | Sorulmaz, dosyada "yok" yazıyor |

### Yaş sınırı [S]
**Girildi (31.12.2026), sonuç 4+.**

- Reklam: **evet**.
- Şiddet, kumar, yarışma, sohbet, kullanıcı içeriği, sınırsız internet: **hayır**.
- Konum paylaşma ve tanışma (Kasım 2026'da eklendi): **hayır**.
- "Çocuklar için" olarak işaretleme. Yaşı Apple cevaplardan hesaplar.

### Uygulama gizliliği
AdMob ve izin ekranı paketlerinin kendi gizlilik dosyalarına göre (31.12.2026). Aptabase'in saydığı olaylar "Ürün etkileşimi" içindedir.

| Veri | Amaçlar | Kimliğe bağlı | Takip |
|---|---|---|---|
| Yaklaşık konum | Üçüncü taraf reklamı, geliştirici reklamı, analiz, uygulama işlevi | Evet | Hayır |
| Cihaz kimliği | Üçüncü taraf reklamı, geliştirici reklamı, analiz | Evet | **Evet** |
| Ürün etkileşimi | Üçüncü taraf reklamı, geliştirici reklamı, analiz, uygulama işlevi | Evet | Hayır |
| Reklam verileri | Üçüncü taraf reklamı, geliştirici reklamı, analiz | Evet | Hayır |
| Çökme verileri | Analiz | Hayır | Hayır |
| Performans verileri | Üçüncü taraf reklamı, geliştirici reklamı, analiz, uygulama işlevi | Hayır | Hayır |
| Diğer tanılama verileri | Üçüncü taraf reklamı, geliştirici reklamı, analiz | Hayır | Hayır |

- Takip sorusu: **evet**, oyun takip izni istiyor.
- **[C]** Son sürümde tabloyu Xcode gizlilik raporuyla bir kez daha karşılaştırır.
- **[S]** Cevapları girer.

### İnceleme notu
İnceleyen kişi takip iznini 1. bölümde göremez, bu yüzden yerini yazıyoruz. Taslak:

> "No account is needed. The tracking permission request appears when level 2 opens, after level 1 is won. In regions that require it, the ad consent form is shown first. Full-screen ads appear only after a won level, from level 6 on, at least 3 minutes apart. Rewarded ads play only when the player taps a button that says so. There is nothing to buy."

Ad, telefon ve e-postayı **[S]** girer.

## Aşama 5: Son sürüm

1. **[S]** Üç AdMob kimliğini verir.
2. **[C]** iPhone kimliklerini iki yere yazar: `lib/services/google_ads.dart`, `ios/Runner/Info.plist`. Geliştirirken test reklamları kalır, gerçek kimlik yalnızca mağaza sürümünde çalışır.
3. **[C]** Sürümü K8'e göre ayarlar, bütün testleri çalıştırır, arşivi oluşturur.
4. **[C]** Kontrol eder:
   - Aptabase anahtarı verilmiş, olaylar geliyor.
   - Bölüm seçici yok.
   - Test reklam kimliği kalmadı.
   - Gizlilik raporu cevaplarla aynı.
   - iPad'de iPhone görünümünde düzgün açılıyor. iPad sürümü yok, ama Apple orada da deneyebilir.
5. **[S]** Yüklemeyi onaylar. Kendi telefonunu AdMob'da test cihazı yapar.
6. **[S]** TestFlight'tan indirip son kez dener: ilk açılış, izin ekranları, bir geçiş reklamı, bir ödüllü reklam, uçak modu.

Xcode 26.2 şu an yeterli. Nisan 2027'den sonraki yüklemeler iOS 27 SDK'sı ister, yani Xcode 27 gerekir.

## Aşama 6: İncelemeye gönder [S]

- [ ] Sürüm sayfada seçili
- [ ] İki dilde metin ve görseller tamam
- [ ] Gizlilik, destek ve pazarlama adresleri açılıyor
- [ ] Yaş sınırı, uygulama gizliliği, fiyat ve ülkeler dolu
- [ ] AB satıcı durumu tamam
- [ ] İnceleme notu ve iletişim bilgisi yazılı
- [ ] Yayımlama: "elle yayımla". Onaydan sonra günü sen seçersin

Reddedilirse Apple'ın mesajını olduğu gibi bana ver.

## Aşama 7: Yayından sonra

1. **[S]** AdMob'da uygulamayı mağaza sayfasına bağla, `app-ads.txt` doğrulamasını başlat. AdMob uygulamayı bundan sonra inceler, bu genelde birkaç gün sürer. **O zamana kadar az reklam çıkması normaldir.**
2. **[C]** Bir hafta sonra ölçüme bakar: oyuncular hangi bölümde bırakıyor, hangi bölüm çok kaybettiriyor.
3. **[S]** Yorumları okur, K10'a yeniden bakar.
4. İlk güncelleme adayları: 8 yeni motif, günlük bulmaca sonucunu paylaşma.
5. Android ayrı bir plan ister: imza anahtarı, simge, AdMob kimlikleri, Google Play kaydı ve test şartları.

## Kaynaklar

- [Apple: zorunlu alanlar](https://developer.apple.com/help/app-store-connect/reference/app-information/required-localizable-and-editable-properties/)
- [Apple: Çin ve Vietnam şartları](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/)
- [Apple: yaş sınırındaki yeni sorular](https://developer.apple.com/help/app-store-connect/release-notes/)
- [Apple: ekran görüntüsü ölçüleri](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)
- [Apple: AB satıcı durumu](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/)
- [Apple: Nisan 2027 SDK şartı](https://developer.apple.com/news/?id=k1mtkt1k)
- [Apple: TestFlight'a dışarıdan davet](https://developer.apple.com/help/app-store-connect/test-a-beta-version/invite-external-testers/)
- [Google: AdMob'un topladığı veriler](https://developers.google.com/admob/ios/privacy/data-disclosure)
- [Google: app-ads.txt](https://support.google.com/admob/answer/9363762?hl=en)
- [Google: uygulama incelemesi](https://support.google.com/admob/answer/10564477?hl=en)
- [Aptabase fiyatları](https://aptabase.com/pricing)

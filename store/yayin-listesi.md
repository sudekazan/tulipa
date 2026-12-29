# Yayın listesi (eski)

**Geçerli plan: [yayin-plani.md](yayin-plani.md).** Açık işler [GitHub Issues'ta](https://github.com/sudekazan/tulipa/issues). Bu dosya yalnızca eski işaretler için duruyor, yeni iş eklenmez.

Kod tarafı test reklamlarıyla hazır. Aşağıdakiler Sude'nin hesaplarını ya da kararını istiyor.

## Reklam
- [ ] AdMob hesabını aç, ödeme bilgisinin eklenebildiğini doğrula. Olmazsa başka bir reklam ağı seçilecek.
- [ ] AdMob'da iPhone uygulamasını, bir geçiş ve bir ödüllü reklam birimini oluştur.
- [ ] Test kimliklerini gerçekleriyle değiştir (3 yer):
  - `lib/services/google_ads.dart`: reklam birimleri
  - `ios/Runner/Info.plist`: `GADApplicationIdentifier`
  - `android/app/src/main/AndroidManifest.xml`: `APPLICATION_ID`
- [ ] AdMob > Gizlilik ve mesajlaşma: Avrupa izin mesajını oluştur ve yayınla. Bu olmadan Avrupa'da izin ekranı çıkmaz.
- [ ] Geliştirici sitesinin köküne `app-ads.txt` koy. İçine AdMob'un verdiği satırı olduğu gibi yapıştır.
- [ ] Gerçek kimliklerle kendi telefonunda denerken cihazını AdMob'da test cihazı olarak ekle.

## Mağaza
- [ ] Tulipa adını App Store Connect'te ve TÜRKPATENT'te kontrol et.
- [ ] Gizlilik politikasını sitede yayınla (`assets/legal/privacy_en.txt` ve `privacy_tr.txt`), adresini App Store Connect'e yaz.
- [ ] Destek adresini yaz. Gizlilik metni sorular için oraya yönlendiriyor.
- [ ] `store/magaza-metinleri.md` taslağını onayla.
- [ ] App Store "Uygulama gizliliği" sorularını AdMob'un veri açıklaması sayfasına göre doldur.
- [ ] Yaş sınırı: çocuklara yönelik olarak işaretleme.
- [ ] Simgenin SVG'si ya da 1024 piksellik asıl dosyası varsa `assets/images/icon.png` yerine koy, `dart run flutter_launcher_icons` çalıştır. Şimdiki simge belgedeki 300 piksellik logodan büyütüldü.

## Deneme
- [ ] iPhone'da baştan sona oyna, özellikle 71-100. bölümlerin zorluğuna bak.
- [x] Müziği ve sesleri dinle. (27.12.2026)
- [x] Kapatıp açınca bölüm kaldığı yerden sürüyor mu bak. (27.12.2026)
- [x] İpucu, Karıştır ve Devam et reklamlarını dene: ödül reklam bitince gelmeli. (27.12.2026, test reklamlarıyla)
- [x] Uçak modunda dene: oyun açılmalı, ödüllü düğmeler "internet gerekli" yazmalı. (27.12.2026)
- [ ] Eski ve küçük ekranlı bir iPhone'da akıcılığa bak.
- [x] Sürüm numarasını belirle: 1.0.0. (27.12.2026)
- [ ] Arşivle, TestFlight'a yükle.

## Ölçüm
- [x] Servis seç: Aptabase. (27.12.2026) Kodu hazır, anahtar verilmeden derlenince hiçbir yere veri gitmiyor.

## Android'den önce
- [ ] İmza anahtarı ve uyarlanabilir simge.

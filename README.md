# Tulipa

Türk çini ve kilim motifli, süresiz ve cansız üçlü taş eşleştirme oyunu.

**Durum:** Geliştiriliyor, henüz mağazada değil. Flutter ile yazıldı, Türkçe ve İngilizce. Önce iPhone, sonra Android.

[![Testler](https://github.com/sudekazan/tulipa/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/sudekazan/tulipa/actions/workflows/ci.yml)

<p>
  <img src="store/screenshots/tr/1-home.png" width="24%" alt="Ana ekran">
  <img src="store/screenshots/tr/2-game.png" width="24%" alt="Oyun ekranı">
  <img src="store/screenshots/tr/4-collection.png" width="24%" alt="Motif koleksiyonu">
  <img src="store/screenshots/tr/5-won.png" width="24%" alt="Bölüm kazanma ekranı">
</p>

Üstü açık taşlara dokunulur, taşlar 7 yuvalı çubuğa iner. Aynı motiften üçü yan yana gelince silinir. Bütün taşlar silinince bölüm kazanılır, çubuk dolunca kaybedilir.

## Mimari

```mermaid
flowchart TD
    UI["Ekranlar ve parçaları<br>lib/screens, lib/widgets"] --> App["Oyun yönetimi ve kayıt<br>lib/app"]
    UI --> Game["Oyun kuralları, bölüm üretici, çözücü<br>lib/game (saf Dart)"]
    App --> Game
    App <--> Services["Reklam, ses, hatırlatma, ölçüm<br>lib/services"]
    UI --> Services
```

`lib/game` hiçbir pakete, Flutter'a bile bağlı değildir. Bu yüzden kurallar ekran açmadan test edilir. Sunucu yoktur, ilerleme telefonda saklanır.

## Üç zor karar

**1. Her bölümün çözülebilir olduğu nasıl garanti ediliyor?**
Taşları rastgele dizip sonra çözüm aramak yerine bölüm, çözümüyle birlikte kurulur. Üretici dolu tahtayı, her adımda üstü açık bir taşı kaldırarak boşaltır. Her taşa motifini kaldırıldığı anda verir ve yalnızca çubukta en fazla 4 (büyük bölümlerde 5) taş bırakacak motifleri seçer. Çubuk 7 taşta dolduğu için bu sıra hep kazandırır. Taşlar bu sırayla numaralanır: 0, 1, 2… diye almak bölümü bitirir.
Testler ilk 300 bölümü ve iki yıllık günlük bulmacayı bu sırayla oynar. Üreticiden bağımsız bir çözücü de ilk 100 bölümü baştan çözer. Kod: [`motif_dealer.dart`](lib/game/motif_dealer.dart), [`solver.dart`](lib/game/solver.dart).

**2. Aynı bölüm her telefonda nasıl aynı kalıyor?**
Dart'ın hazır `Random` sınıfı, sürümler arasında aynı sayıları vereceğine söz vermez. Bu yüzden bölümler projedeki küçük bir sayı üretecinden ([`seeded_random.dart`](lib/game/seeded_random.dart)) çıkar. Bedeli: yayından sonra üretici değiştirilemez, yoksa oyuncuların bölümleri değişir. Bir test bunu denetler.

**3. İşe yaramayacak bir yardım için reklam izletmemek.**
İpucu düğmesine basılınca önce çözücü o anki durumu çözer. Çözüm bulunamazsa reklam açılmaz, karıştırma önerilir. Karıştırma da kurtaramayacaksa bu, reklamdan önce söylenir. Kod: [`shuffle.dart`](lib/game/shuffle.dart), [`game_controller.dart`](lib/app/game_controller.dart).

## Kurulum

Flutter 3.50.3 (Dart 3.14.3) gerekir.

```bash
flutter pub get
flutter run
```

Reklamlar Google'ın test kimlikleriyle gelir. Ölçüm, `--dart-define=APTABASE_KEY=...` verilmedikçe kapalıdır.

## Testler

```bash
flutter analyze
flutter test
```

Oyun kuralları, bölüm üretici, çözücü, ekran akışları ve reklam kuralları test edilir. İkisi de her PR'da ve `main` dalında GitHub Actions ile çalışır.

## Bilinen sınırlar

- Android sürümü henüz derlenip denenmedi.
- Çözülebilir olmak, her hamlenin güvenli olduğu anlamına gelmez: oyuncu yanlış taşlarla çubuğu doldurup kaybedebilir.
- Çözücü 100.000 adımda sonuca varamazsa durumu "bilinmiyor" sayar ve ipucu vermez.
- CI uygulamayı derlemez, yalnızca kodu inceler ve testleri çalıştırır.

## Yapay zekâ kullanımı

Kod, testler ve bu belge Claude Code ile yazıldı. Commit'lerdeki ortak yazar satırları bunu gösterir. Oyunun kararları, telefonda denenmesi ve onayı Sude Kazan'a aittir.

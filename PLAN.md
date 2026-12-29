# Tulipa iyileştirme planı

27.12.2026 tarihli kullanıcı değerlendirmesindeki bütün maddeleri kapsar. **Durum (27.12.2026):** Yedi öneri kabul edildi. 1, 2 ve 3. aşamanın kodu bitti, testleri geçti. Zorluk, sesler, karıştırma efekti, kaldığı yerden devam, test reklamları ve uçak modu 27.12.2026'da iPhone 11'de denendi. Zorluk aynı gün yeniden dengelendi, yeni hâli telefonda denenmedi. 4. aşama yayından sonraya kaldı, 5. aşamada başka kişilerin denemesi bekleniyor. Açık işler [GitHub Issues'ta](https://github.com/sudekazan/tulipa/issues).

Tırnak içindeki metinler öneridir. Onaylanınca İngilizceleriyle birlikte çeviri dosyalarına girer.

## Kararlar (öneriler kabul edildi)

| # | Karar | Öneri | Eski kural |
|---|---|---|---|
| K1 | Alıştırmada yazı olsun mu? | Evet, üç kısa cümle | Yazısız |
| K2 | İlk ipucu ücretsiz mi? | Evet, oyun boyunca 1 kez | Hepsi reklamlı |
| K3 | Günlük bulmaca ne zaman açılsın? | 5. bölüm bitince | İlk dakikadan açık |
| K4 | Günlükte hangi motifler çıksın? | Yalnızca 6. bölüme kadar açılan 10 motif. Herkese aynı kalır, sürpriz bozulmaz | 16 motifin hepsi |
| K5 | Yeni zorluk tablosu | Aşama 2'deki tablo | CLAUDE.md'deki tablo |
| K6 | Zemin rengi bölümler ilerledikçe değişsin mi? | Evet, renkleri Sude seçer | Tek zemin |
| K7 | 8 yeni motif yayından önce mi gelsin? | Evet, çizimler yetişirse | 16 motif |

7 yuva aynı kalır.

## Aşama 1: Oyunu öğretmek ve ipucu

En önce, çünkü herkesi ilk günde etkiliyor.

1. **Alıştırma (K1).** 1. bölümde sırayla: "Parlayan taşlara dokun" → "Aynı üç taş silinir" → "7 yer dolarsa bölüm biter". Oyuncu oynadıkça ilerler, ayrı ekran açılmaz.
2. **Koyu taş.** Dokununca hafifçe sallanır. İlk seferinde "Önce üstündeki taşı kaldır" yazar.
3. **İpucu parlaması.** Taş öne gelir, biraz büyür, kalın sarı çerçeve alır. Yandaki taşlar üstünü örtmez. Alıştırmadaki taşlar da aynı görünümü kullanır.
4. **İlk ipucu ücretsiz (K2).** Düğmede "ücretsiz" yazar, internet olmasa da çalışır. Sonrakiler reklamlıdır.
5. **Geri al.** Soluktayken "3 hak" yerine "önce taş al", hak bitince "hak bitti" yazar.
6. **Günlük bulmaca (K3, K4).** Açılana kadar kartta "5. bölümden sonra açılır" yazar.
7. **Kafa karıştıran yazılar.** "1 gün üst üste" → "Seri başladı". Yeni bölüme geçerken "Oyuna dön" → "Devam". "Çubuk doldu" → "7 yer de doldu".
8. **Küçük yazılar.** Oyun düğmelerindeki "3 hak" ve "reklam izle" 12,5'ten 14 puntoya çıkar.

**Bitti sayılması için:** Her madde için ekran testi var. Küçük ekranda ve büyük yazıda taşma yok. Oyunu hiç görmemiş biri yardım almadan 2. bölüme geçiyor.

## Aşama 2: Zorluk ve motiflerin sırası

İki isteği birlikte çözer: baş kısım daha çeşitli olur, 31. bölümdeki duvar kalkar. Motif sayısı artık açılan motif sayısına bağlı olmaz. Oyuncunun motifleri artar ama bir bölümde hepsi birden çıkmaz.

| Bölüm | Motif | Katman | Taş | Bot eski | Bot yeni |
|---|---|---|---|---|---|
| 1-5 | 6 | 2 | 18-27 | %95 | %98 |
| 6-15 | 9 | 3 | 36-42 | %71 | %64 |
| 16-30 | 9-10 | 3 | 45-54 | %59 | %55 |
| 31-50 | 9 | 4 | 54-63 | %11 | %51 |
| 51-70 | 10 | 4 | 63-72 | %12 | %35 |
| 71-100 | 10-11 | 4 | 75-96 | %3 | %28 |

Bot basit oynar, dikkatli bir oyuncu daha çok kazanır. Sayılar yalnızca karşılaştırma içindir.

1. **Yeni zorluk tablosu (K5).** 100. bölümden sonraki dalga da aynı ölçüde yumuşar, ayarı ölçülerek bulunur.
2. **Motifler erken açılır:** 6: karanfil, çintemani, elibelinde, servi · 16: penç, hayat ağacı · 24: kuş · 31: muska · 40: hançer yaprağı · 55: pıtrak.
3. Yeni açılan motif, açıldığı bölümde mutlaka çıkar.
4. 100 bölüm yeniden üretilir.

**Bitti sayılması için:** Bütün bölümler testte yardımsız çözülüyor. Bot sonuçları tabloya yakın, hiçbir geçişte ani düşüş yok. Sude 30-35 ve 71-75. bölümleri telefonda deniyor. Bunun için yalnızca geliştirme sürümünde görünen bir bölüm seçici eklenir.

**Dikkat:** Bu aşama yayından önce bitmeli. Yayından sonra bölümler değiştirilemez.

## Aşama 3: İlerleme hissi

Silinmenin en büyük nedeni olarak gördüğüm sorun. Önce iki ekranın çizimi gösterilir, Sude seçince kodlanır.

1. **Kazanma kartı.** Boş beklemez. "Elibelinde'ye 3 bölüm kaldı" gibi bir satır ve dolan bir çubuk gösterir. Sıradaki motif gölge olarak görünür.
2. **Ana ekran.** Oyna düğmesinin altında aynı ilerleme görünür. Harita eklenmez.
3. **Zemin (K6).** Belirli bölüm aralıklarında renk değişir. Taşların okunaklılığı her renkte kontrol edilir.
4. **Koleksiyon.** Karta dokununca motif büyük açılır, iki üç cümlelik bilgi çıkar. "Süsleme yaprağı" gibi zayıf anlamlar yeniden yazılır. Bilgiler kaynaktan doğrulanır, uydurulmaz.
5. **Ertesi güne neden.** İlk günlük bulmaca bitince bir kez "Yarın hatırlatayım mı?" sorulur. Hayır denirse bir daha sorulmaz.

**Bitti sayılması için:** Kazanan oyuncu sırada ne olduğunu ekranda görüyor. İki dilde ve küçük ekranda taşma yok.

## Aşama 4: 8 yeni motif (K7)

Adaylar: sümbül, gül, rumi, bulut, küpe, bukağı, saçbağı, kurt izi.

- **Sude'den gereken:** Aynı tarzda 8 çizim, saydam PNG ya da SVG. Varsa 1024 piksellik simge de.
- **Benim işim:** Anlamları kaynaktan doğrulamak, eklemek, 55. bölümden sonraki açılışlara dağıtmak, bölümleri yeniden üretmek.

Aşama 1-3 bunu beklemez. Çizimler yayına yetişmezse yeni motifler yalnızca 100. bölümden sonra gelir, ilk 100 bölüm değişmez.

## Aşama 5: Gerçek deneme

Kod testleriyle görülemeyen her şey burada:

- Müzik, sesler, animasyonun akıcılığı, titreşim
- Test reklamları, takip izni ekranı, uçak modu
- Yarım kalan oyunun sürmesi
- En az 3 kişi: biri 50 yaş üstü, biri benzer oyun oynayan. Yardım edilmez, takıldıkları yer not alınır.

**Bitti sayılması için:** Üçü de yardımsız 5. bölümü geçiyor. Çıkan sorunlar yayından önce düzeltiliyor.

## Aşama 6: Yayın

`store/yayin-plani.md` geçerlidir. Mağaza görselleri ve metinleri, değişen ekranlara göre yenilenir.

## Sıra

1 → 2 → 3 → 5 → 6. Aşama 4 çizimler gelince araya girer, en geç aşama 5'ten önce.

## Dokunulmayacaklar

Motif çizimleri, taş boyutu, 7 yuva, "Devam et" reklamı, çözüm kalmayınca reklam açmadan söylemesi. Süre, can, banner, satın alma ve harita eklenmez.

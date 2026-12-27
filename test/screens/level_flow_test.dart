import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/services/feedback.dart';
import 'package:tulipa/widgets/celebration.dart';

import 'fakes.dart';

void main() {
  testWidgets('ilk bölüm reklamsız oynanır, kartlar çıkar, 2. bölüme geçilir', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester);
    await phone.tap('Oyna');
    expect(find.text('Bölüm 1'), findsOneWidget);
    expect(find.text('İpucu'), findsNothing);
    expect(phone.ads.started, isFalse);

    expect(find.text('Parlayan taşlara dokun'), findsOneWidget);
    await phone.playTiles(0, 3);
    await phone.wait();
    expect(find.text('Aynı üç taş silinir'), findsOneWidget);
    await phone.playTiles(3, 6);
    await phone.wait();
    expect(find.text('7 yer dolarsa kaybedersin'), findsOneWidget);
    await phone.playTiles(6, 9);
    await phone.wait();
    expect(find.text('7 yer dolarsa kaybedersin'), findsNothing);
    await phone.playTiles(9, generateLevel(1).length);
    await phone.wait(Celebration.duration.inMilliseconds + 1500);
    expect(find.text('1. bölüm tamam'), findsOneWidget);
    expect(find.text('Yeni motife 4 bölüm kaldı'), findsOneWidget);
    expect(phone.feedback.events, contains(GameEvent.win));

    await phone.tap('Sonraki bölüm');
    expect(find.text('İlk motiflerin'), findsOneWidget);
    expect(find.text('Koçboynuzu'), findsOneWidget);
    await phone.tap('Devam');
    expect(find.text('Bölüm 2'), findsOneWidget);
    expect(phone.ads.started, isTrue);
  });

  testWidgets('Sonraki bölüm düğmesi reklam kapanınca çalışır', (tester) async {
    final tiles = generateLevel(7);
    final phone = await TestPhone.start(tester, level: 7);
    phone.ads.openInterstitial = Completer();
    await phone.tap('Oyna');
    await phone.playTiles(0, tiles.length - 1);
    expect(phone.ads.interstitialsAfter, isEmpty);

    await phone.tapTile(tiles.length - 1);
    await phone.wait(Celebration.duration.inMilliseconds + 1500);
    expect(phone.ads.interstitialsAfter, [7]);
    // The card shows no empty room where the button will be.
    expect(find.text('Sonraki bölüm'), findsNothing);

    phone.ads.openInterstitial!.complete();
    await phone.wait();
    await phone.tap('Sonraki bölüm');
    expect(find.text('Bölüm 8'), findsOneWidget);
  });

  testWidgets('bölüm sonu reklamı yalnızca gösterildiyse sayılır', (
    tester,
  ) async {
    for (final isShown in [true, false]) {
      final phone = await TestPhone.start(tester, level: 7);
      phone.ads.hasInterstitial = isShown;
      await phone.tap('Oyna');
      await phone.winLevel(7);
      expect(phone.analytics.events, contains('level_win'));
      expect(phone.analytics.events.contains('ad_interstitial'), isShown);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('zor bölüm önceden söylenir, kazanınca ayrı kutlanır', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester, level: 20);
    phone.progress.markReview();
    expect(find.text('Bölüm 20 · Zor bölüm'), findsOneWidget);
    await phone.tap('Oyna');
    expect(find.text('Zor bölüm'), findsOneWidget);
    await phone.winLevel(20);
    expect(find.text('Zor bölümü geçtin!'), findsOneWidget);

    await phone.tap('Sonraki bölüm');
    expect(find.text('Zor bölüm'), findsNothing);
  });

  testWidgets('puan bir kez, 15. bölümden sonra reklamın yerine istenir', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester, level: 14);
    await phone.tap('Oyna');
    await phone.winLevel(14);
    expect(phone.reviews.asked, 0);

    await phone.tap('Sonraki bölüm');
    await phone.winLevel(15);
    expect(phone.reviews.asked, 1);
    expect(phone.ads.interstitialsAfter, [14]);

    await phone.tap('Sonraki bölüm');
    await phone.tap('Devam');
    await phone.winLevel(16);
    expect(phone.reviews.asked, 1);
    expect(phone.ads.interstitialsAfter, [14, 16]);
  });

  testWidgets('yeni motif, açıldığı bölümün başında tanıtılır', (tester) async {
    final phone = await TestPhone.start(tester, level: 24);
    await phone.tap('Oyna');
    expect(find.text('Yeni motif'), findsOneWidget);
    expect(find.text('Kuş'), findsOneWidget);
    expect(find.text('Şans, mutluluk, güç'), findsOneWidget);
    await phone.tap('Devam');

    // Not again once the level is under way.
    await phone.tapTile(0);
    await tester.tap(find.byTooltip('Duraklat'));
    await phone.wait();
    await phone.tap('Ana ekran');
    await phone.tap('Oyna');
    expect(find.text('Yeni motif'), findsNothing);
  });

  group('Duraklat', () {
    testWidgets('müzik ve ses oyundan çıkmadan kapatılır', (tester) async {
      final phone = await TestPhone.start(tester, level: 7);
      await phone.tap('Oyna');
      await tester.tap(find.byTooltip('Duraklat'));
      await phone.wait();
      await phone.tap('Müzik');
      await phone.tap('Ses efektleri');
      expect(phone.settings.music, isFalse);
      expect(phone.settings.sound, isFalse);
      await phone.tap('Oyuna dön');
      await phone.tapTile(0);
      expect(phone.progress.savedLevelGame(7)!.tray, hasLength(1));
    });

    testWidgets('baştan başlamadan önce sorar', (tester) async {
      final phone = await TestPhone.start(tester, level: 7);
      await phone.tap('Oyna');
      await phone.tapTile(0);

      await tester.tap(find.byTooltip('Duraklat'));
      await phone.wait();
      await phone.tap('Baştan başla');
      expect(find.text('Baştan başlansın mı?'), findsOneWidget);
      await phone.tap('Vazgeç');
      expect(phone.progress.savedLevelGame(7)!.tray, hasLength(1));

      await tester.tap(find.byTooltip('Duraklat'));
      await phone.wait();
      await phone.tap('Baştan başla');
      await phone.tap('Baştan başla');
      expect(phone.progress.savedLevelGame(7)!.tray, isEmpty);
    });

    testWidgets('hiç taş alınmadıysa sormaz', (tester) async {
      final phone = await TestPhone.start(tester, level: 7);
      await phone.tap('Oyna');
      await tester.tap(find.byTooltip('Duraklat'));
      await phone.wait();
      await phone.tap('Baştan başla');
      expect(find.text('Baştan başlansın mı?'), findsNothing);
      expect(find.text('Duraklatıldı'), findsNothing);
    });
  });
}

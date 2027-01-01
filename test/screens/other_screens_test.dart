import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/widgets/celebration.dart';

import 'fakes.dart';

void main() {
  testWidgets('günlük bulmaca bitince seri artar, geçiş reklamı çıkmaz', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester, level: 20);
    await phone.tap('Günlük bulmaca');
    await phone.playTiles(0, generateDaily(phone.now).length);
    await phone.wait(Celebration.duration.inMilliseconds + 1500);
    expect(find.text('Seri başladı'), findsOneWidget);
    expect(phone.ads.interstitialsAfter, isEmpty);
    await phone.tap('Ana ekran');
    await phone.tap('Evet, hatırlat');
    expect(phone.settings.reminder, isTrue);
    expect(phone.reminders.scheduled, isNotNull);
    expect(find.text('Tamam. Yenisi yarın gelecek'), findsOneWidget);
  });

  testWidgets('koleksiyon açılan ve kilitli motifleri gösterir', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester, level: 6);
    await phone.tap('Koleksiyon');
    expect(find.text('16 motiften 10 tanesi'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('24. bölümde açılır'), 200);
  });

  testWidgets('koleksiyon kartına dokununca hikâyesi açılır', (tester) async {
    final phone = await TestPhone.start(tester, level: 6);
    await phone.tap('Koleksiyon');
    await phone.tap('Nar');
    expect(find.textContaining('pek çok tane taşır'), findsOneWidget);
    await phone.tap('Kapat');
    expect(find.textContaining('pek çok tane taşır'), findsNothing);
  });

  testWidgets('hatırlatma yalnızca bir kez teklif edilir', (tester) async {
    final phone = await TestPhone.start(tester, level: 20);
    for (final isFirst in [true, false]) {
      await phone.tap('Günlük bulmaca');
      await phone.playTiles(0, generateDaily(phone.now).length);
      await phone.wait(Celebration.duration.inMilliseconds + 1500);
      await phone.tap('Ana ekran');
      if (isFirst) await phone.tap('Hayır');
      expect(find.text('Koleksiyon'), findsOneWidget);
      phone.now = phone.now.add(const Duration(days: 1));
      await phone.tap('Koleksiyon');
      await tester.tap(find.byTooltip('Geri'));
      await phone.wait();
    }
    expect(phone.settings.reminder, isFalse);
  });

  testWidgets('günlük bulmaca 5. bölüm bitince açılır', (tester) async {
    final phone = await TestPhone.start(tester, level: 5);
    expect(find.text('5. bölümden sonra açılır'), findsOneWidget);
    await phone.tap('Günlük bulmaca');
    expect(find.text('Oyna'), findsOneWidget);

    phone.progress.completeLevel(5);
    await phone.tap('Koleksiyon');
    await tester.tap(find.byTooltip('Geri'));
    await phone.wait();
    await phone.tap('Günlük bulmaca');
    expect(find.text('Oyna'), findsNothing);
  });

  testWidgets('ayarlarda oyunun sürümü yazar', (tester) async {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version: ([\d.]+)',
      multiLine: true,
    ).firstMatch(pubspec)![1];
    final phone = await TestPhone.start(tester);
    await phone.tap('Ayarlar');
    expect(find.text('Sürüm $version'), findsOneWidget);
  });

  testWidgets('ayarlardaki destek satırı destek sayfasını açar', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester);
    await phone.tap('Ayarlar');
    await phone.tap('Destek');
    expect(phone.support.opened, 1);
    expect(find.textContaining('sudenurkazan.com.tr'), findsNothing);
  });

  testWidgets('destek sayfası açılamazsa adresi yazar', (tester) async {
    final phone = await TestPhone.start(tester, language: 'en');
    phone.support.opens = false;
    await phone.tap('Settings');
    await phone.tap('Support');
    expect(find.textContaining('sudenurkazan.com.tr'), findsOneWidget);
  });

  testWidgets('dil ayarı hemen değişir', (tester) async {
    final phone = await TestPhone.start(tester);
    await phone.tap('Ayarlar');
    await phone.tap('Türkçe');
    await tester.tap(find.text('English').last);
    await phone.wait();
    expect(find.text('Settings'), findsOneWidget);
    expect(phone.settings.languageCode, 'en');
  });

  testWidgets('bildirim izni verilmezse hatırlatma kapalı kalır', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester);
    await phone.tap('Ayarlar');
    phone.reminders.allowed = false;
    await phone.tap('Günlük hatırlatma');
    expect(phone.settings.reminder, isFalse);
    expect(find.textContaining('bildirimler kapalı'), findsOneWidget);

    phone.reminders.allowed = true;
    await phone.tap('Günlük hatırlatma');
    expect(phone.settings.reminder, isTrue);
    expect(phone.reminders.scheduled!.title, contains('Taşların'));
  });

  // flutter test --dart-define=LEVEL_PICKER=true test/screens/other_screens_test.dart
  testWidgets('deneme sürümünde seçilen bölüme gidilir', (tester) async {
    final phone = await TestPhone.start(tester, level: 3);
    await phone.tap('Ayarlar');
    await tester.enterText(find.byType(TextField), '31');
    await phone.tap('Git');
    expect(find.text('Bölüm 31'), findsOneWidget);
    await phone.tap('Oyna');
    await phone.tap('Devam');
    expect(find.text('Bölüm 31'), findsOneWidget);
  }, skip: !const bool.fromEnvironment('LEVEL_PICKER'));
}

import 'package:flutter_test/flutter_test.dart';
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
    expect(find.text('1 gün üst üste'), findsOneWidget);
    expect(phone.ads.interstitialsAfter, isEmpty);
    await phone.tap('Ana ekran');
    expect(find.text('Tamam. Yenisi yarın gelecek'), findsOneWidget);
  });

  testWidgets('koleksiyon açılan ve kilitli motifleri gösterir', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester, level: 6);
    await phone.tap('Koleksiyon');
    expect(find.text('16 motiften 8 tanesi'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('16. bölümde açılır'), 200);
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
    expect(phone.reminders.scheduled!.title, contains('Günlük bulmacan'));
  });
}

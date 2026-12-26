import 'dart:async';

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

    await phone.playTiles(0, generateLevel(1).length);
    await phone.wait(Celebration.duration.inMilliseconds + 1500);
    expect(find.text('1. bölüm tamam'), findsOneWidget);
    expect(phone.feedback.events, contains(GameEvent.win));

    await phone.tap('Sonraki bölüm');
    expect(find.text('İlk motiflerin'), findsOneWidget);
    expect(find.text('Koçboynuzu'), findsOneWidget);
    await phone.tap('Oyuna dön');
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
    expect(find.text('Sonraki bölüm').hitTestable(), findsNothing);

    phone.ads.openInterstitial!.complete();
    await phone.wait();
    await phone.tap('Sonraki bölüm');
    expect(find.text('Bölüm 8'), findsOneWidget);
  });

  testWidgets('yeni motif, açıldığı bölümün başında tanıtılır', (tester) async {
    final phone = await TestPhone.start(tester, level: 16);
    await phone.tap('Oyna');
    expect(find.text('Yeni motif'), findsOneWidget);
    expect(find.text('Elibelinde'), findsOneWidget);
    expect(find.text('Annelik, bereket'), findsOneWidget);
    await phone.tap('Oyuna dön');

    // Not again once the level is under way.
    await phone.tapTile(0);
    await tester.tap(find.byTooltip('Duraklat'));
    await phone.wait();
    await phone.tap('Ana ekran');
    await phone.tap('Oyna');
    expect(find.text('Yeni motif'), findsNothing);
  });
}

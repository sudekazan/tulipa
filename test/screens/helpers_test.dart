import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tulipa/services/ads.dart';

import 'fakes.dart';

void main() {
  bool buttonWorks(WidgetTester tester, String label) =>
      tester
          .widget<FilledButton>(
            find.ancestor(
              of: find.text(label),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed !=
      null;

  group('Ödüllü düğmeler', () {
    testWidgets('internet ya da reklam yoksa sebebini yazar', (tester) async {
      final phone = await TestPhone.start(tester, level: 12);
      await phone.tap('Oyna');
      expect(buttonWorks(tester, 'İpucu'), isTrue);

      phone.ads.change(RewardedStatus.offline);
      await phone.wait();
      expect(find.text('internet gerekli'), findsNWidgets(2));
      expect(buttonWorks(tester, 'İpucu'), isFalse);

      phone.ads.change(RewardedStatus.unavailable);
      await phone.wait();
      expect(find.text('Şu an reklam yok'), findsNWidgets(2));
      expect(buttonWorks(tester, 'Karıştır'), isFalse);

      // The game itself goes on.
      await phone.tapTile(0);
      expect(buttonWorks(tester, 'Geri al'), isTrue);
    });

    testWidgets('ödül kazanılmadan ipucu verilmez', (tester) async {
      final phone = await TestPhone.start(tester, level: 12);
      await phone.tap('Oyna');
      phone.ads.earns = false;
      await phone.tap('İpucu');
      expect(phone.ads.rewardedShown, 1);
      expect(_glowingTiles(tester), 0);

      phone.ads.earns = true;
      await phone.tap('İpucu');
      expect(_glowingTiles(tester), 1);
    });

    testWidgets('çözümü kalmayan durumda reklam açılmaz', (tester) async {
      final phone = await TestPhone.start(
        tester,
        level: 12,
        saved: {'game.level': saveWithSixMotifs(12)},
      );
      await phone.tap('Oyna');
      await phone.tap('İpucu');
      expect(phone.ads.rewardedShown, 0);
      expect(find.textContaining('Geri al ya da baştan'), findsOneWidget);
      await phone.tap('Karıştır');
      expect(phone.ads.rewardedShown, 0);
    });
  });

  testWidgets('çubuk dolunca Devam et 3 taşı kenara alır, yalnızca bir kez', (
    tester,
  ) async {
    final phone = await TestPhone.start(
      tester,
      level: 12,
      saved: {'game.level': lostSave(12)},
    );
    await phone.tap('Oyna');
    expect(find.text('Çubuk doldu'), findsOneWidget);

    phone.ads.earns = false;
    await phone.tap('Devam et');
    expect(find.text('Çubuk doldu'), findsOneWidget);

    phone.ads.earns = true;
    await phone.tap('Devam et');
    expect(find.text('Çubuk doldu'), findsNothing);
    final state = phone.progress.savedLevelGame(12)!;
    expect(state.hold, hasLength(3));

    for (final tile in state.hold) {
      await phone.tapTile(tile.id);
    }
    await phone.wait(800);
    expect(find.text('Çubuk doldu'), findsOneWidget);
    expect(find.text('Devam et'), findsNothing);
    expect(phone.ads.interstitialsAfter, isEmpty);

    await phone.tap('Baştan başla');
    expect(phone.progress.savedLevelGame(12)!.tray, isEmpty);
  });
}

int _glowingTiles(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(find.byType(DecoratedBox))
    .where(
      (box) => switch (box.decoration) {
        BoxDecoration(:final boxShadow?) => boxShadow.any(
          (shadow) => shadow.spreadRadius == 4,
        ),
        _ => false,
      },
    )
    .length;

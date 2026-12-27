import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tulipa/app/progress.dart';
import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/services/ads.dart';
import 'package:tulipa/services/feedback.dart';
import 'package:tulipa/widgets/game_board.dart';
import 'package:tulipa/widgets/tile_view.dart';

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

  group('Karıştırma', () {
    Finder face(int id) => find.descendant(
      of: find.byKey(ValueKey('tile-$id')),
      matching: find.byType(TileView),
    );
    List<Offset> places(WidgetTester tester, int count) => [
      for (var id = 0; id < count; id++) tester.getCenter(face(id)),
    ];
    List<Object> motifs(WidgetTester tester, int count) => [
      for (var id = 0; id < count; id++)
        tester.widget<TileView>(face(id)).motif,
    ];

    testWidgets('taşlar ortada toplanır, yeni motiflerle yerine döner', (
      tester,
    ) async {
      final phone = await TestPhone.start(tester, level: 12);
      await phone.tap('Oyna');
      final count = generateLevel(12).length;
      final placesBefore = places(tester, count);
      final motifsBefore = motifs(tester, count);
      double spread(List<Offset> all) {
        final center = all.reduce((a, b) => a + b) / count.toDouble();
        return all.fold(0.0, (sum, place) => sum + (place - center).distance);
      }

      await tester.tap(find.text('Karıştır'));
      await phone.wait(100);
      expect(motifs(tester, count), motifsBefore);
      await phone.wait(400);
      expect(spread(places(tester, count)), lessThan(spread(placesBefore) / 2));

      // Tiles cannot be picked while they fly.
      await tester.tap(
        find.byKey(const ValueKey('tile-0')),
        warnIfMissed: false,
      );
      await phone.wait(1000);
      expect(phone.progress.savedLevelGame(12)!.tray, isEmpty);

      expect(places(tester, count), placesBefore);
      expect(motifs(tester, count), isNot(motifsBefore));
      expect(motifs(tester, count), [
        for (var id = 0; id < count; id++)
          phone.progress
              .savedLevelGame(12)!
              .board
              .firstWhere((tile) => tile.id == id)
              .motif,
      ]);
      expect(
        phone.feedback.events.where((e) => e == GameEvent.shuffle),
        hasLength(1),
      );
      await phone.tapTile(0);
      expect(phone.progress.savedLevelGame(12)!.tray, hasLength(1));
    });

    testWidgets('hareketi azalt açıksa taşlar yerinden oynamaz', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      final phone = await TestPhone.start(tester, level: 12);
      await phone.tap('Oyna');
      final count = generateLevel(12).length;
      final placesBefore = places(tester, count);
      final motifsBefore = motifs(tester, count);
      await tester.tap(find.text('Karıştır'));
      await phone.wait(500);
      expect(places(tester, count), placesBefore);
      await phone.wait(1000);
      expect(motifs(tester, count), isNot(motifsBefore));
    });
  });

  testWidgets('ilk ipucu ücretsizdir, internet olmadan da çalışır', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester, level: 12, hasFreeHint: true);
    phone.ads.status = RewardedStatus.offline;
    await phone.tap('Oyna');
    expect(find.text('ücretsiz'), findsOneWidget);
    await phone.tap('İpucu');
    expect(phone.ads.rewardedShown, 0);
    expect(_glowingTiles(tester), 1);

    // Only once, also after the app was closed.
    expect(find.text('ücretsiz'), findsNothing);
    expect(Progress(phone.store).hasFreeHint, isFalse);
  });

  testWidgets('çözümü kalmayan durumda ücretsiz ipucu harcanmaz', (
    tester,
  ) async {
    final phone = await TestPhone.start(
      tester,
      level: 12,
      hasFreeHint: true,
      saved: {'game.level': saveWithSixMotifs(12)},
    );
    await phone.tap('Oyna');
    await phone.tap('İpucu');
    expect(find.text('ücretsiz'), findsOneWidget);
  });

  testWidgets('Geri al neden çalışmadığını yazar', (tester) async {
    final phone = await TestPhone.start(tester, level: 12);
    await phone.tap('Oyna');
    expect(find.text('önce taş al'), findsOneWidget);
    for (var left = 3; left > 0; left--) {
      await phone.tapTile(0);
      expect(find.text('$left hak'), findsOneWidget);
      await phone.tap('Geri al');
    }
    expect(find.text('hak bitti'), findsOneWidget);
  });

  testWidgets('üçlüden sonra Geri al, üçlünün geri gelmediğini yazar', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester, level: 7);
    await phone.tap('Oyna');
    var id = 0;
    int left() {
      final state = phone.progress.savedLevelGame(7)!;
      return state.board.length + state.tray.length;
    }

    do {
      await phone.tapTile(id++);
    } while (left() == generateLevel(7).length);
    expect(find.text('üçlü geri alınmaz'), findsOneWidget);
    expect(find.text('önce taş al'), findsNothing);

    await phone.tapTile(id);
    expect(find.text('3 hak'), findsOneWidget);
  });

  testWidgets('koyu taş seçilmez, sebebi yalnızca ilk seferinde yazar', (
    tester,
  ) async {
    final phone = await TestPhone.start(tester, level: 12);
    await phone.tap('Oyna');
    final dark = tester
        .widgetList<GestureDetector>(
          find.descendant(
            of: find.byType(GameBoard),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is GestureDetector &&
                  widget.behavior == HitTestBehavior.opaque,
            ),
          ),
        )
        .first;
    dark.onTap!();
    await phone.wait();
    expect(find.text('Önce üstündeki taşı kaldır.'), findsOneWidget);
    expect(phone.progress.savedLevelGame(12), isNull);

    await phone.wait(4200);
    dark.onTap!();
    await phone.wait();
    expect(find.text('Önce üstündeki taşı kaldır.'), findsNothing);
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
    expect(find.text('7 yer de doldu'), findsOneWidget);

    phone.ads.earns = false;
    await phone.tap('Devam et');
    expect(find.text('7 yer de doldu'), findsOneWidget);

    phone.ads.earns = true;
    await phone.tap('Devam et');
    expect(find.text('7 yer de doldu'), findsNothing);
    final state = phone.progress.savedLevelGame(12)!;
    expect(state.hold, hasLength(3));

    for (final tile in state.hold) {
      await phone.tapTile(tile.id);
    }
    await phone.wait(800);
    expect(find.text('7 yer de doldu'), findsOneWidget);
    expect(find.text('Devam et'), findsNothing);
    expect(phone.ads.interstitialsAfter, isEmpty);

    await phone.tap('Baştan başla');
    expect(phone.progress.savedLevelGame(12)!.tray, isEmpty);
  });
}

int _glowingTiles(WidgetTester tester) => tester
    .widgetList<TileView>(find.byType(TileView))
    .where((tile) => tile.glowing)
    .length;

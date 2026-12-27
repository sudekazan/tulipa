import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tulipa/services/ad_wait.dart';

void main() {
  /// Starts waiting for an ad and tells whether the wait is over.
  Future<bool Function()> open(
    WidgetTester tester,
    AdWait wait, {
    Future<void> Function()? show,
  }) async {
    await tester.pumpWidget(const ColoredBox(color: Color(0xFF000000)));
    var isOver = false;
    wait.run(show ?? () async {}).then((_) => isOver = true);
    await tester.pump();
    return () => isOver;
  }

  testWidgets('reklam kapanınca bekleme biter', (tester) async {
    final wait = AdWait();
    final isOver = await open(tester, wait);
    wait.shown();
    await tester.pump(const Duration(minutes: 2));
    expect(isOver(), isFalse);
    wait.close();
    // The provider may say it twice.
    wait.close();
    await tester.pump();
    expect(isOver(), isTrue);
    expect(wait.wasShown, isTrue);
  });

  testWidgets('reklam hiç açılmazsa oyun beklemeyi bırakır', (tester) async {
    final wait = AdWait();
    final isOver = await open(tester, wait);
    await tester.pump(AdWait.openLimit - const Duration(seconds: 1));
    expect(isOver(), isFalse);
    await tester.pump(const Duration(seconds: 2));
    expect(isOver(), isTrue);
    expect(wait.wasShown, isFalse);
  });

  testWidgets('reklam açılırken hata verirse oyun sürer', (tester) async {
    final wait = AdWait();
    final isOver = await open(
      tester,
      wait,
      show: () async => throw StateError('no ad'),
    );
    await tester.pump();
    expect(isOver(), isTrue);
  });

  testWidgets('kapandığı bildirilmezse ekrana dokununca oyun sürer', (
    tester,
  ) async {
    final wait = AdWait();
    final isOver = await open(tester, wait);
    wait.shown();
    // The ad may still be sliding in.
    await tester.tapAt(const Offset(50, 50));
    await tester.pump();
    expect(isOver(), isFalse);

    await tester.pump(AdWait.settleTime);
    await tester.tapAt(const Offset(50, 50));
    await tester.pump();
    expect(isOver(), isTrue);
  });
}

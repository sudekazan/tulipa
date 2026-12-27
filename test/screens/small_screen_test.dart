import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tulipa/game/level_generator.dart';

import 'fakes.dart';

void main() {
  // A layout that does not fit makes the test fail by itself.
  for (final language in ['tr', 'en']) {
    testWidgets('küçük ekranda ve büyük yazıda taşma olmaz ($language)', (
      tester,
    ) async {
      final phone = await TestPhone.start(
        tester,
        level: 100,
        language: language,
        size: const Size(320, 568),
        textScale: 1.6,
        saved: {'game.level': lostSave(100)},
      );
      final isTurkish = language == 'tr';
      await tester.ensureVisible(
        find.text(isTurkish ? 'Koleksiyon' : 'Collection'),
      );
      await phone.tap(isTurkish ? 'Koleksiyon' : 'Collection');
      await tester.tap(find.byTooltip(isTurkish ? 'Geri' : 'Back'));
      await phone.wait();
      await tester.ensureVisible(find.text(isTurkish ? 'Ayarlar' : 'Settings'));
      await phone.tap(isTurkish ? 'Ayarlar' : 'Settings');
      await tester.tap(find.byTooltip(isTurkish ? 'Geri' : 'Back'));
      await phone.wait();
      await tester.ensureVisible(find.text(isTurkish ? 'Oyna' : 'Play'));
      await phone.tap(isTurkish ? 'Oyna' : 'Play');
      await phone.tap(isTurkish ? 'Baştan başla' : 'Start over');
      for (final tile in generateLevel(100)) {
        final box = tester.getRect(find.byKey(ValueKey('tile-${tile.id}')));
        expect(box.left, greaterThanOrEqualTo(0));
        expect(box.right, lessThanOrEqualTo(320));
        expect(box.width, greaterThan(38));
      }

      await phone.tapTile(0);
      await tester.tap(find.byTooltip(isTurkish ? 'Duraklat' : 'Pause'));
      await phone.wait();
      final restart = find.text(isTurkish ? 'Baştan başla' : 'Start over');
      await tester.ensureVisible(restart);
      await tester.tap(restart);
      await phone.wait();
      final cancel = find.text(isTurkish ? 'Vazgeç' : 'Keep playing');
      await tester.ensureVisible(cancel);
      await tester.pump();
      await tester.tap(cancel);
      await phone.wait();
      expect(phone.progress.savedLevelGame(100)!.tray, hasLength(1));
    });
  }
}

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/game/motif.dart';
import 'package:tulipa/widgets/celebration.dart';
import 'package:tulipa/widgets/motif_info.dart';

import '../test/screens/fakes.dart';

/// Draws the screens without a simulator, at the size the App Store asks for:
/// `flutter test tool/store_screenshots.dart`
///
/// The pictures go to `store/screenshots/<language>`.
void main() {
  setUpAll(_loadFonts);

  for (final (language, play, collection, settings) in [
    ('en', 'Play', 'Collection', 'Settings'),
    ('tr', 'Oyna', 'Koleksiyon', 'Ayarlar'),
  ]) {
    Future<TestPhone> open(WidgetTester tester, int level) async {
      final phone = await TestPhone.start(
        tester,
        level: level,
        language: language,
        size: const Size(440, 956),
        saved: {'dailyStreak': 6, 'lastDaily': 20270104},
      );
      await _loadImages(tester);
      return phone;
    }

    testWidgets('$language: ana ekran, oyun, kutlama', (tester) async {
      final phone = await open(tester, 13);
      await phone.wait();
      await _save(tester, '$language/1-home');

      await phone.tap(play);
      await phone.playTiles(0, 11);
      await phone.wait(1200);
      await _save(tester, '$language/2-game');
    });

    testWidgets('$language: zor bölüm', (tester) async {
      final phone = await open(tester, 92);
      await phone.tap(play);
      await phone.playTiles(0, 14);
      await phone.wait(1200);
      await _save(tester, '$language/3-hard');
    });

    testWidgets('$language: koleksiyon ve ayarlar', (tester) async {
      final phone = await open(tester, 60);
      await phone.tap(collection);
      await _save(tester, '$language/4-collection');
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await phone.wait();
      await phone.tap(settings);
      await _save(tester, '$language/x-settings');
    });

    testWidgets('$language: kazanma', (tester) async {
      final phone = await open(tester, 7);
      await phone.tap(play);
      await phone.playTiles(0, generateLevel(7).length);
      await phone.wait(1100);
      await _save(tester, '$language/5-won');
      await phone.wait(Celebration.duration.inMilliseconds);
      await _save(tester, '$language/x-won-end');
    });

    testWidgets('$language: yeni motif', (tester) async {
      final phone = await open(tester, 16);
      await phone.tap(play);
      await _save(tester, '$language/x-motif');
    });

    testWidgets('$language: kaybetme ve bekleme alanı', (tester) async {
      final phone = await TestPhone.start(
        tester,
        level: 45,
        language: language,
        size: const Size(375, 667),
        saved: {'game.level': lostSave(45)},
      );
      await _loadImages(tester);
      await phone.tap(play);
      await _save(tester, '$language/x-lost');
      await phone.tap(language == 'tr' ? 'Devam et' : 'Continue');
      await _save(tester, '$language/x-hold');
    });
  }
}

Future<void> _save(WidgetTester tester, String name) =>
    tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byType(RepaintBoundary).first,
      );
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      // Pictures that are only for checking stay out of the store folder.
      final isStore = !name.split('/').last.startsWith('x-');
      final folder = isStore ? 'store/screenshots' : 'build/screenshots';
      final file = File('$folder/$name.png');
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(bytes!.buffer.asUint8List());
    });

Future<void> _loadImages(WidgetTester tester) async {
  final context = tester.element(find.byType(Scaffold).first);
  await tester.runAsync(() async {
    for (final asset in [
      'assets/images/icon.png',
      for (final motif in Motif.values) motif.asset,
    ]) {
      await precacheImage(AssetImage(asset), context);
    }
  });
  await tester.pump();
}

Future<void> _loadFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

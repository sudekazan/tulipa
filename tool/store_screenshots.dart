import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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

    _draw('$language: ana ekran, oyun, kutlama', (tester) async {
      final phone = await open(tester, 13);
      await phone.wait();
      await _save(tester, '$language/1-home');

      await phone.tap(play);
      await phone.playTiles(0, 11);
      await phone.wait(1200);
      await _save(tester, '$language/2-game');
    });

    _draw('$language: zor bölüm', (tester) async {
      final phone = await open(tester, 92);
      await phone.tap(play);
      await phone.playTiles(0, 14);
      await phone.wait(1200);
      await _save(tester, '$language/3-hard');
    });

    _draw('$language: koleksiyon ve ayarlar', (tester) async {
      final phone = await open(tester, 60);
      await phone.tap(collection);
      await _save(tester, '$language/4-collection');
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await phone.wait();
      await phone.tap(settings);
      await _save(tester, '$language/x-settings');
    });

    _draw('$language: kazanma', (tester) async {
      final phone = await open(tester, 7);
      await phone.tap(play);
      await phone.playTiles(0, generateLevel(7).length);
      await phone.wait(1100);
      await _save(tester, '$language/5-won');
      await phone.wait(Celebration.duration.inMilliseconds);
      await _save(tester, '$language/x-won-end');
    });

    _draw('$language: öğretme ve ipucu', (tester) async {
      final isTurkish = language == 'tr';
      final phone = await TestPhone.start(
        tester,
        language: language,
        hasFreeHint: true,
        size: const Size(414, 896),
      );
      await _loadImages(tester);
      await _save(tester, '$language/x-first-home');
      await phone.tap(play);
      await _save(tester, '$language/x-lesson-1');
      await phone.playTiles(0, 7);
      await phone.wait();
      await _save(tester, '$language/x-lesson-3');
      await phone.playTiles(7, generateLevel(1).length);
      await phone.wait(Celebration.duration.inMilliseconds + 1500);
      await phone.tap(isTurkish ? 'Sonraki bölüm' : 'Next level');
      await phone.tap(isTurkish ? 'Devam' : 'Go on');
      await _save(tester, '$language/x-level-2');
      await phone.tap(isTurkish ? 'İpucu' : 'Hint');
      await _save(tester, '$language/x-hint');
    });

    _draw('$language: günlük ve koleksiyon kartı', (tester) async {
      final isTurkish = language == 'tr';
      final phone = await open(tester, 25);
      await phone.tap(isTurkish ? 'Günlük bulmaca' : 'Daily puzzle');
      await phone.playTiles(0, generateDaily(phone.now).length);
      await phone.wait(Celebration.duration.inMilliseconds + 1500);
      await phone.tap(isTurkish ? 'Ana ekran' : 'Home');
      await _save(tester, '$language/x-reminder');
      await phone.tap(isTurkish ? 'Hayır' : 'No, thanks');
      await _save(tester, '$language/x-home-25');
      await phone.tap(collection);
      await phone.tap(isTurkish ? 'Lale' : 'Tulip');
      await _save(tester, '$language/x-story');
    });

    _draw('$language: karıştırma', (tester) async {
      final phone = await open(tester, 92);
      await phone.tap(play);
      await tester.tap(find.text(language == 'tr' ? 'Karıştır' : 'Shuffle'));
      await tester.pump();
      for (var i = 1; i <= 12; i++) {
        await tester.pump(const Duration(milliseconds: 90));
        await _save(tester, '$language/x-shuffle-$i');
      }
      await phone.wait();
    });

    for (final level in [25, 35, 45, 58]) {
      _draw('$language: zemin $level', (tester) async {
        final phone = await open(tester, level);
        await phone.tap(play);
        await phone.playTiles(0, 5);
        await phone.wait(800);
        await _save(tester, '$language/x-level-$level');
      });
    }

    _draw('$language: duraklat ve geri al', (tester) async {
      final phone = await open(tester, 7);
      await phone.tap(play);
      await phone.playTiles(0, 12);
      await phone.wait();
      await _save(tester, '$language/x-undo');
      await tester.tap(find.byIcon(Icons.pause_rounded));
      await phone.wait();
      await _save(tester, '$language/x-pause');
      await phone.tap(language == 'tr' ? 'Baştan başla' : 'Start over');
      await _save(tester, '$language/x-restart');
    });

    _draw('$language: zor bölüm işareti', (tester) async {
      final phone = await open(tester, 50);
      phone.progress.markReview();
      await _save(tester, '$language/x-hard-home');
      await phone.tap(play);
      await _save(tester, '$language/x-hard-start');
      await phone.playTiles(0, generateLevel(50).length);
      await phone.wait(1100);
      await _save(tester, '$language/x-hard-won');
      await phone.wait(Celebration.duration.inMilliseconds);
    });

    _draw('$language: yeni motif', (tester) async {
      final phone = await open(tester, 16);
      await phone.tap(play);
      await _save(tester, '$language/x-motif');
    });

    _draw('$language: kaybetme ve bekleme alanı', (tester) async {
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

/// Tests draw shadows as black boxes unless told otherwise.
void _draw(String name, WidgetTesterCallback body) =>
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      try {
        await body(tester);
      } finally {
        debugDisableShadows = true;
      }
    });

Future<void> _save(WidgetTester tester, String name) => tester.runAsync(
  () async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    final image = await boundary.toImage(pixelRatio: 3);
    final pixels = await image.toByteData();
    // Pictures that are only for checking stay out of the store folder.
    final isStore = !name.split('/').last.startsWith('x-');
    final folder = isStore ? 'store/screenshots' : 'build/screenshots';
    final file = File('$folder/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(
      _encodeOpaquePng(pixels!.buffer.asUint8List(), image.width, image.height),
    );
  },
);

/// A PNG without an alpha channel, so that it cannot cause trouble when it is
/// uploaded to the App Store. Flutter's own encoder always adds one.
Uint8List _encodeOpaquePng(Uint8List rgba, int width, int height) {
  // Every row starts with its filter: 0, stored as is.
  final rows = Uint8List(height * (1 + width * 3));
  var to = 0;
  for (var from = 0; from < rgba.length; from += 4) {
    if (from % (width * 4) == 0) to++;
    if (rgba[from + 3] != 255) throw StateError('The picture is see-through.');
    rows[to++] = rgba[from];
    rows[to++] = rgba[from + 1];
    rows[to++] = rgba[from + 2];
  }

  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8) // Bits per color.
    ..setUint8(9, 2); // Red, green and blue, no alpha.
  final png = BytesBuilder()
    ..add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  for (final (type, data) in [
    ('IHDR', header.buffer.asUint8List()),
    ('IDAT', ZLibEncoder(level: 9).convert(rows)),
    ('IEND', const <int>[]),
  ]) {
    final body = [...ascii.encode(type), ...data];
    png
      ..add(_uint32(data.length))
      ..add(body)
      ..add(_uint32(_crc32(body)));
  }
  return png.takeBytes();
}

Uint8List _uint32(int value) =>
    (ByteData(4)..setUint32(0, value)).buffer.asUint8List();

/// The checksum that ends every part of a PNG.
int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = crc.isOdd ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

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

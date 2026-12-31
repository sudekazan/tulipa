import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tulipa/app/theme.dart';
import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/game/motif.dart';
import 'package:tulipa/widgets/celebration.dart';
import 'package:tulipa/widgets/motif_info.dart';

import '../test/screens/fakes.dart';

/// The App Store pictures in page order: the screen, the title and the line
/// under it.
const _posters = {
  'en': [
    (
      screen: '2-game',
      title: 'Match three,\nclear the board',
      detail: 'Tap the open tiles. Three of a kind disappear.',
    ),
    (
      screen: '5-won',
      title: 'No timer,\nno lives',
      detail: 'Play at your own pace, even without internet.',
    ),
    (
      screen: '4-collection',
      title: 'Every motif\nhas a meaning',
      detail: 'Discover 16 from Turkish tiles and kilims.',
    ),
    (
      screen: '3-hard',
      title: '100 levels,\nthen many more',
      detail: 'Every level can be won without helpers.',
    ),
    (
      screen: '1-home',
      title: 'A new puzzle\nevery day',
      detail: 'The daily puzzle is the same for everyone.',
    ),
  ],
  'tr': [
    (
      screen: '2-game',
      title: 'Üçünü eşleştir,\ntahtayı temizle',
      detail: 'Açık taşlara dokun, aynı üç taş silinsin.',
    ),
    (
      screen: '5-won',
      title: 'Süre yok,\ncan yok',
      detail: 'Kendi hızında oyna, internet olmasa da.',
    ),
    (
      screen: '4-collection',
      title: 'Her motifin\nbir anlamı var',
      detail: 'Çini ve kilimlerden 16 motif keşfet.',
    ),
    (
      screen: '3-hard',
      title: '100 bölüm\nve devamı',
      detail: 'Her bölüm yardımcı kullanmadan kazanılabilir.',
    ),
    (
      screen: '1-home',
      title: 'Her gün yeni\nbir bulmaca',
      detail: 'Günlük bulmaca herkes için aynı.',
    ),
  ],
};

/// Draws the screens without a simulator, at the size the App Store asks for:
/// `flutter test tool/store_screenshots.dart`
///
/// The plain screens go to `store/screenshots/<language>`, the ones with a
/// title for the App Store page to `store/appstore/<language>`.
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

Future<void> _save(WidgetTester tester, String name) =>
    tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byType(RepaintBoundary).first,
      );
      final image = await boundary.toImage(pixelRatio: 3);
      // Pictures that are only for checking stay out of the store folder.
      final [language, screen] = name.split('/');
      final isStore = !screen.startsWith('x-');
      await _write(
        image,
        '${isStore ? 'store/screenshots' : 'build/screenshots'}/$name.png',
      );
      for (final (i, poster) in _posters[language]!.indexed) {
        if (poster.screen != screen) continue;
        await _write(
          await _drawPoster(image, poster.title, poster.detail),
          'store/appstore/$language/${i + 1}-${screen.substring(2)}.png',
        );
      }
    });

Future<void> _write(ui.Image image, String path) async {
  final pixels = await image.toByteData();
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(
      _encodeOpaquePng(pixels!.buffer.asUint8List(), image.width, image.height),
    );
}

/// [screen] in a phone frame under a title, as large as [screen] itself.
Future<ui.Image> _drawPoster(ui.Image screen, String title, String detail) {
  final size = Size(screen.width.toDouble(), screen.height.toDouble());
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(Offset.zero & size, Paint()..color = AppColors.tileFace);
  _drawStars(canvas, size, keepClear: const Rect.fromLTRB(60, 100, 1260, 560));

  // The title keeps its place, whether it needs one line or two.
  const titleArea = Rect.fromLTRB(80, 130, 1240, 420);
  final titleText = _layOut(
    title,
    AppText.title.copyWith(fontSize: 118, height: 1.14, color: AppColors.brand),
    titleArea.width,
    maxLines: 2,
  );
  titleText.paint(
    canvas,
    titleArea.center - titleText.size.center(Offset.zero),
  );
  final detailText = _layOut(
    detail,
    const TextStyle(
      fontFamily: 'Poppins',
      fontWeight: FontWeight.w500,
      fontSize: 46,
      color: AppColors.inkSoft,
    ),
    titleArea.width,
    maxLines: 1,
  );
  detailText.paint(canvas, Offset((size.width - detailText.width) / 2, 456));

  const bezel = 20.0;
  const width = 960.0;
  final phone = Rect.fromLTWH(
    (size.width - width) / 2,
    610,
    width,
    width * size.height / size.width,
  );
  final shape = RRect.fromRectAndRadius(phone, const Radius.circular(96));
  final frame = shape.inflate(bezel);
  canvas
    ..drawRRect(
      frame.shift(const Offset(0, 24)),
      Paint()
        ..color = const Color(0x402E2620)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36),
    )
    ..drawRRect(frame, Paint()..color = AppColors.ink)
    ..clipRRect(shape)
    ..drawImageRect(
      screen,
      Offset.zero & size,
      phone,
      Paint()..filterQuality = FilterQuality.medium,
    );
  return recorder.endRecording().toImage(screen.width, screen.height);
}

TextPainter _layOut(
  String text,
  TextStyle style,
  double width, {
  required int maxLines,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    maxLines: maxLines,
  )..layout(maxWidth: width);
  if (painter.didExceedMaxLines) throw StateError('Too long: $text');
  return painter;
}

/// The faint stars of the game's own background, in a colour for light paper.
void _drawStars(Canvas canvas, Size size, {required Rect keepClear}) {
  final paint = Paint()
    ..color = AppColors.tileEdge.withValues(alpha: 0.35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.6;
  const step = 192.0;
  var odd = false;
  for (var y = step / 4; y < size.height + step; y += step * 0.75) {
    for (var x = odd ? step / 2 : 0.0; x < size.width + step; x += step) {
      if (keepClear.contains(Offset(x, y))) continue;
      for (final angle in [0.0, pi / 4]) {
        canvas
          ..save()
          ..translate(x, y)
          ..rotate(angle)
          ..drawRect(
            Rect.fromCenter(center: Offset.zero, width: 66, height: 66),
            paint,
          )
          ..restore();
      }
    }
    odd = !odd;
  }
}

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

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tulipa/app/theme.dart';
import 'package:tulipa/game/motif.dart';
import 'package:tulipa/widgets/common.dart';
import 'package:tulipa/widgets/motif_info.dart';
import 'package:tulipa/widgets/tile_view.dart';

import 'store_png.dart';

/// Draws the wide pictures of the App Store page without a simulator:
/// `flutter test tool/store_artwork.dart`
///
/// They carry no words, so one picture serves every language. Both are laid out
/// at half their size. Apple crops them differently on every device; only the
/// safe area is always visible.
void main() {
  testWidgets('başlık görseli', (tester) async {
    await _draw(tester, 'header', const Size(1920, 823), _header);
  });

  testWidgets('arama görseli', (tester) async {
    await _draw(tester, 'search', const Size(1920, 1280), _search);
  });
}

/// Three equal tiles, with other tiles around them. Safe area: 549, 247 to
/// 1371, 577.
final _header = [
  _tile(Motif.pomegranate, 150, 190, 170, covered: true),
  _tile(Motif.eye, 330, 330, 170, covered: true),
  _tile(Motif.ramsHorn, 120, 520, 170, covered: true),
  _tile(Motif.carnation, 210, 340, 170),
  _tile(Motif.runningWater, 400, 640, 170, covered: true),
  _tile(Motif.seljukStar, 330, 60, 170),
  _tile(Motif.cypress, 270, 700, 170),
  _tile(Motif.bird, -20, 60, 170),
  _tile(Motif.amulet, 0, 640, 170),
  _tile(Motif.cintamani, 1600, 190, 170, covered: true),
  _tile(Motif.sazLeaf, 1420, 330, 170, covered: true),
  _tile(Motif.burr, 1630, 520, 170, covered: true),
  _tile(Motif.eye, 1540, 340, 170),
  _tile(Motif.carnation, 1350, 640, 170, covered: true),
  _tile(Motif.ramsHorn, 1420, 60, 170),
  _tile(Motif.pomegranate, 1480, 700, 170),
  _tile(Motif.treeOfLife, 1770, 60, 170),
  _tile(Motif.runningWater, 1750, 640, 170),
  for (var i = 0; i < 3; i++) _tile(Motif.tulip, 582 + i * 262, 257, 232),
];

/// A board above the tray, where the third tulip is about to land. Safe area:
/// 418, 383 to 1502, 897.
final _search = [
  for (final (row, motifs) in const [
    [
      Motif.eye,
      Motif.carnation,
      Motif.runningWater,
      Motif.pomegranate,
      Motif.ramsHorn,
      Motif.cypress,
      Motif.seljukStar,
      Motif.bird,
    ],
    [
      Motif.amulet,
      Motif.pomegranate,
      Motif.cintamani,
      Motif.eye,
      Motif.carnation,
      Motif.burr,
      Motif.runningWater,
      Motif.treeOfLife,
    ],
    [
      Motif.runningWater,
      Motif.ramsHorn,
      Motif.cypress,
      Motif.seljukStar,
      Motif.sazLeaf,
      Motif.eye,
      Motif.pomegranate,
      Motif.carnation,
    ],
  ].indexed)
    for (final (i, motif) in motifs.indexed)
      _tile(motif, 320 + i * 162, -40 + row * 200, 160, covered: true),
  for (final (motif, x, y) in const [
    (Motif.pomegranate, 401.0, 60.0),
    (Motif.ramsHorn, 1373.0, 60.0),
    (Motif.seljukStar, 725.0, 60.0),
    (Motif.cintamani, 1049.0, 60.0),
    (Motif.carnation, 563.0, 440.0),
    (Motif.runningWater, 1211.0, 440.0),
  ])
    _tile(motif, x, y, 160),
  _tile(Motif.ramsHorn, 90, 830, 160, covered: true),
  _tile(Motif.burr, 250, 1000, 160, covered: true),
  _tile(Motif.cypress, 10, 950, 160),
  _tile(Motif.amulet, 170, 1120, 160),
  _tile(Motif.pomegranate, 460, 1130, 160),
  _tile(Motif.sazLeaf, 1670, 830, 160, covered: true),
  _tile(Motif.eye, 1510, 1000, 160, covered: true),
  _tile(Motif.treeOfLife, 1750, 950, 160),
  _tile(Motif.bird, 1590, 1120, 160),
  _tile(Motif.cintamani, 1300, 1130, 160),
  const _Tray(rect: Rect.fromLTWH(418, 700, 1084, 194)),
  for (final (i, motif) in [Motif.tulip, Motif.tulip, Motif.eye].indexed)
    _tile(motif, 435 + i * 151, 713, 144),
  _tile(Motif.tulip, 806, 400, 200, glowing: true),
];

Widget _tile(
  Motif motif,
  double left,
  double top,
  double width, {
  bool covered = false,
  bool glowing = false,
}) => Positioned(
  left: left,
  top: top,
  width: width,
  height: width * TileView.aspect,
  child: TileView(motif: motif, covered: covered, glowing: glowing),
);

class _Tray extends StatelessWidget {
  const _Tray({required this.rect});

  final Rect rect;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: rect,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.tray,
        borderRadius: BorderRadius.circular(36),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          spacing: 7,
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.traySlot,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _draw(
  WidgetTester tester,
  String name,
  Size size,
  List<Widget> children,
) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  debugDisableShadows = false;
  try {
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          // Glowing tiles stand still.
          data: MediaQueryData(size: size, disableAnimations: true),
          child: RepaintBoundary(
            key: key,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox.fromSize(
                    size: size / 2.4,
                    child: const PatternBackground(child: SizedBox()),
                  ),
                ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (final motif in Motif.values) {
        await precacheImage(AssetImage(motif.asset), key.currentContext!);
      }
    });
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await savePng(
        await boundary.toImage(pixelRatio: 2),
        'store/appstore/$name.png',
      );
    });
  } finally {
    debugDisableShadows = true;
  }
}

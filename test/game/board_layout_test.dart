import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/game/board_layout.dart';
import 'package:tulipa/game/seeded_random.dart';
import 'package:tulipa/game/tile.dart';

void main() {
  /// Every tile count the difficulty rules use, with its number of layers.
  final sizes = [
    for (var n = 18; n <= 27; n += 3) (n, 2),
    for (var n = 36; n <= 54; n += 3) (n, 3),
    for (var n = 60; n <= 87; n += 3) (n, 4),
    for (var n = 90; n <= 120; n += 3) (n, 5),
  ];

  bool overlap(Spot a, Spot b) =>
      (a.x - b.x).abs() < Tile.size && (a.y - b.y).abs() < Tile.size;

  test('en az 12 farklı şekil vardır', () {
    final outlines = {
      for (final shape in BoardShape.values)
        ([
          for (final spot in buildLayout(shape, 120, 5, SeededRandom(1)))
            if (spot.layer == 0) '${spot.x},${spot.y}',
        ]..sort()).join(' '),
    };
    expect(BoardShape.values.length, greaterThanOrEqualTo(12));
    expect(outlines, hasLength(BoardShape.values.length));
  });

  for (final shape in BoardShape.values) {
    test('${shape.name} her boyda kurallara uyar', () {
      for (final (count, layers) in sizes) {
        final reason = '${shape.name}, $count taş';
        final spots = buildLayout(shape, count, layers, SeededRandom(count));

        expect(spots, hasLength(count), reason: reason);
        expect(
          {for (final s in spots) s.layer},
          {for (var i = 0; i < layers; i++) i},
          reason: reason,
        );
        for (final spot in spots) {
          expect(spot.x, inInclusiveRange(0, maxBoardWidth - Tile.size));
          expect(spot.y, inInclusiveRange(0, maxBoardHeight - Tile.size));
          expect(
            spots.where((s) => s.layer == spot.layer && overlap(s, spot)),
            hasLength(1),
            reason: '$reason: aynı katmanda çakışma',
          );
          if (spot.layer > 0) {
            expect(
              spots.any((s) => s.layer == spot.layer - 1 && overlap(s, spot)),
              isTrue,
              reason: '$reason: havada duran taş',
            );
          }
        }
      }
    });
  }
}
